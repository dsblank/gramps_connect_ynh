# Gramps Connect for YunoHost

[Gramps Connect](https://github.com/dsblank/gramps-connect) is a genealogy app in the browser, built on Gramps. This is its [YunoHost](https://yunohost.org) package.

**Status: experimental, not in the YunoHost catalog.** It runs the published `tiny-host` Docker image, so it installs Docker if needed. Install it from this repository:

```
sudo yunohost app install https://github.com/dsblank/gramps_connect_ynh
```

It needs a domain or subdomain of its own and about 1 GB of RAM. See [doc/DESCRIPTION.md](doc/DESCRIPTION.md), [doc/PRE_INSTALL.md](doc/PRE_INSTALL.md) and [doc/ADMIN.md](doc/ADMIN.md).

Based on YunoHost's [example_ynh](https://github.com/YunoHost/example_ynh), with thanks to [@romjeromealt](https://github.com/romjeromealt) for the [first draft](https://github.com/romjeromealt/gramps-connect-yunohost).
