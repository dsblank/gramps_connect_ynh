### Where things are

Everything Gramps Connect keeps (trees, accounts, photos, the search index and its secret key) is in `__DATA_DIR__`, mounted into the container as `/data`. The container's settings are in `__INSTALL_DIR__/gramps-connect.env`, and its log is `/var/log/__APP__/__APP__.log`.

### Backups

YunoHost backups include the whole data folder. While the app is running, the backup also stores a consistent copy of each database, which restore puts back in place.

### Firewall reloads restart Docker

Reloading YunoHost's firewall (for example when another app opens a port) deletes Docker's network rules, which Docker only creates when it starts. This package restarts Docker after each firewall reload to put them back, so Gramps Connect, and any other Docker container on the server, is unavailable for about 20 seconds.

### Email

Password resets and invitations by email aren't set up by this package yet. To add them, put the `GRAMPSWEB_EMAIL_*` settings (see the [Deploying guide](https://github.com/dsblank/gramps-connect/wiki/Deploying)) in `__INSTALL_DIR__/gramps-connect.env` and restart the service. Note that the container can't reach a mail server on `localhost`.
