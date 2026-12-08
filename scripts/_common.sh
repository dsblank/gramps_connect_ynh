#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

# The Gramps Connect "tiny-host" image this package version runs: one
# container with the web server, the background-job worker and SQLite.
# To move to a new release, change the tag and digest together (and the
# manifest's version).
image_tag="tiny-host-1.17.0"
image_digest="sha256:292a235fe6b1b1dd3d6d1a4415e892e781e3e9dfd949581d4458c3809c208ef9"
image="ghcr.io/dsblank/gramps-connect:${image_tag}@${image_digest}"

# Install Debian's Docker only if there is no Docker yet. A server that
# already runs Docker (for example Docker CE from docker.com) keeps its
# own: Debian's docker.io package conflicts with docker-ce.
_install_docker_if_missing() {
    if ! command -v docker >/dev/null 2>&1; then
        ynh_apt_install_dependencies docker.io
    fi
    systemctl enable --now docker --quiet
    _ensure_docker_network
}

_ensure_docker_network() {
    # A YunoHost firewall reload deletes Docker's NAT rules, and Docker only
    # makes them when it starts; without them the container can't start
    # ("No chain/target/match"). hooks/post_nftables handles later reloads.
    if ! nft list chain ip nat DOCKER >/dev/null 2>&1; then
        ynh_print_info "Restarting Docker to restore its network rules..."
        systemctl restart docker
    fi
}

_pull_image() {
    docker pull --quiet "$image" >/dev/null
}

# The container runs as the app's system user, so the files it writes in
# the data folder belong to that user. Used in gramps-connect.env.
_set_ids() {
    puid=$(id -u "$app")
    pgid=$(id -g "$app")
}

# A consistent copy of the SQLite databases (trees, accounts, search
# index) for the backup, taken with SQLite's own backup API while the app
# keeps running. The live files could be mid-write while YunoHost copies
# them; restore puts these copies back in their place.
_snapshot_databases() {
    local snapshot="$data_dir/backup-snapshot"
    ynh_safe_rm "$snapshot"
    if ! systemctl is-active --quiet "$app"; then
        # Stopped: the files are already consistent.
        return 0
    fi
    _set_ids
    if ! docker exec -i --user "$puid:$pgid" "$app" python3 - <<'EOF'
import os
import sqlite3

out = "/data/backup-snapshot"
for root, dirs, files in os.walk("/data"):
    if root == out or root.startswith(out + "/"):
        continue
    for name in files:
        if not name.endswith((".db", ".sqlite")):
            continue
        src = os.path.join(root, name)
        dst = os.path.join(out, os.path.relpath(src, "/data"))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        source = sqlite3.connect(src)
        target = sqlite3.connect(dst)
        source.backup(target)
        target.close()
        source.close()
EOF
    then
        ynh_safe_rm "$snapshot"
        ynh_print_warn "Could not take a consistent copy of the databases; backing up the live files instead."
    fi
}

# After restoring the data folder: put the backup's database copies in
# place of the files copied while the app was running.
_apply_database_snapshot() {
    local snapshot="$data_dir/backup-snapshot"
    [ -d "$snapshot" ] || return 0
    local rel
    while IFS= read -r -d '' rel; do
        rel="${rel#./}"
        rm -f "$data_dir/$rel-wal" "$data_dir/$rel-shm"
        mv -f "$snapshot/$rel" "$data_dir/$rel"
    done < <(cd "$snapshot" && find . -type f -print0)
    ynh_safe_rm "$snapshot"
}
