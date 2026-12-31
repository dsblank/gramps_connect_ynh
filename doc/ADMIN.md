### Where things are

Everything Gramps Connect keeps (trees, accounts, photos, the search index and its secret key) is in `__DATA_DIR__`, mounted into the container as `/data`. The container's settings are in `__INSTALL_DIR__/gramps-connect.env`, and its log is `/var/log/__APP__/__APP__.log`.

### Docker

Gramps Connect runs from the official "tiny-host" image (`ghcr.io/dsblank/gramps-connect`), which has the web server, the background worker and its databases in one container. If the server had no Docker, this package installed Debian's `docker.io` package, and removing the app removes it again, along with anything else you run in that Docker, unless another YunoHost app needs it too. If Docker was already there (for example Docker CE from docker.com), that one is used and left alone.

### Backups

YunoHost backups include the whole data folder. While the app is running, the backup also stores a consistent copy of each database, which restore puts back in place.

The safety backup YunoHost makes by itself before an upgrade is different: it leaves out the data folder, so it has **no trees, accounts or photos**. Make a full backup yourself before upgrading:

```
sudo yunohost backup create --apps __APP__
```

### Email

Password resets and invitations are sent through YunoHost's own mail server, from `__APP__@__DOMAIN__`, using a mail account YunoHost made for the app. To send through another mail server instead, change the `GRAMPSWEB_EMAIL_*` settings in `__INSTALL_DIR__/gramps-connect.env` (see the [Deploying guide](https://github.com/dsblank/gramps-connect/wiki/Deploying)) and restart the service. An upgrade rewrites that file; YunoHost keeps a copy of your version and tells you.

### Network

The container shares the server's network rather than Docker's, and the web server inside it listens on `127.0.0.1` only, behind YunoHost's nginx. Because of that, reloading YunoHost's firewall doesn't affect it.
