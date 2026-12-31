# Gramps Connect for YunoHost

<p>
  <a href="https://github.com/sponsors/dsblank"><img alt="Sponsor on GitHub" src="https://img.shields.io/badge/Sponsor-db61a2?style=for-the-badge&logo=githubsponsors&logoColor=white"></a>
  <a href="https://ko-fi.com/dsblank"><img alt="Support on Ko-fi" src="https://img.shields.io/badge/Ko--fi-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white"></a>
</p>

Your Gramps family tree in the browser, shared with your family, running on
your own [YunoHost](https://yunohost.org) server.

[Gramps Connect](https://github.com/dsblank/gramps-connect) is built on
[Gramps](https://gramps-project.org/), the free genealogy program. Import a
GEDCOM or Gramps file (or start from scratch), then invite relatives to view,
add photos and stories, and fix dates, each with their own account. Not sure
yet? [Watch the tour](https://dsblank.github.io/gramps-connect/tour/) first.

This repository is its YunoHost package. **It is experimental and not in
YunoHost's app catalog**, so you install it from this address.

## What you need

- **A YunoHost server** (version 12.1 or later), on an ordinary x86_64 PC or
  server, or on 64-bit ARM such as a Raspberry Pi 4 or 5.
- **A domain or subdomain of its own**, such as `family.example.com`.
  Gramps Connect can't be installed under a path such as
  `example.com/gramps`.
- **About 1 GB of free memory** while importing a large tree. Day to day it
  needs much less.
- **About 1 GB of free disk space** for the app, plus room for your trees
  and photos.
- **Docker.** The package runs Gramps Connect's ready-made "tiny-host"
  image, and installs Docker if your server doesn't have it yet.
- **A family tree file** if you have one: GEDCOM (`.ged`, which almost every
  genealogy program and website can export) or Gramps XML (`.gramps`).

## Install it

1. In YunoHost's admin page, open **Domains** and add the domain or
   subdomain for Gramps Connect, if it isn't there yet.
2. Open **Applications → Install**, scroll to the bottom, and paste this
   address into the box for installing a custom app:

   ```
   https://github.com/dsblank/gramps_connect_ynh
   ```

3. Confirm the warning that the app isn't from the catalog, choose the
   domain, and leave the app open to **Visitors**.

From a terminal, the same install is:

```
sudo yunohost app install https://github.com/dsblank/gramps_connect_ynh
```

## First steps

1. **Open the app right away** at its address. The first time, it asks you
   to **create the administrator account**. Until you do, whoever opens the
   page first can take that role. Pick a strong password: this account can
   do everything.
2. **Create a tree.** Your Home page has a **Create a family tree…** button.
   Click **New…**, give the tree a name, click **Create**, then **Select
   Family Tree** to open it.
3. **Bring in your data** (optional). **Family Trees → Import** takes a
   GEDCOM or Gramps file. It shows what's in the file before anything is
   added. A big tree can take a few minutes; a progress bar shows how far
   along it is.
4. **Invite your family.** Open your user menu, then **Administration →
   Users**, and add an account for each relative. Choose a role for each:
   from viewing only, up to editing.

## Letting relatives in

Relatives sign in with their own Gramps Connect accounts, not YunoHost
ones, so leave the app open to **Visitors** in YunoHost's permissions. If
you limit it to YunoHost users, only people with an account on your server
can reach it.

## Keeping your tree safe

YunoHost's own backups include all of Gramps Connect's trees, accounts and
photos, and restoring one brings them back as they were. Removing the app
deletes them, so back up first.

Inside the app, **Family Trees → Make Backup…** saves a whole tree as a
`.gramps` file you can download, and that desktop Gramps can open too.
Photos and documents are saved separately: the Make Backup dialog has a
**Download media** button for them.

Edits made in the app can also be undone from the tree's history, so a
mistake by you or a relative doesn't need a backup to fix.

## Updates

This package moves to the newest Gramps Connect release about once a week.
Nothing changes on your server until you upgrade, and because the app isn't
from YunoHost's catalog, YunoHost doesn't tell you when there is a newer
version.

**Make a full backup first.** YunoHost makes a safety backup before every
upgrade, but that one leaves out your trees, accounts and photos. This one
includes them:

```
sudo yunohost backup create --apps gramps_connect
```

Then upgrade, which downloads about 650 MB:

```
sudo yunohost app upgrade gramps_connect -u https://github.com/dsblank/gramps_connect_ynh
```

Your trees and accounts stay as they are.

## Email

Password resets and invitations by email go out through YunoHost's own
mail server, from an address like `gramps_connect@family.example.com`.
Nothing needs to be set up.

## Help

- [Gramps Connect wiki](https://github.com/dsblank/gramps-connect/wiki):
  how everything works
- [Gramps Connect forum](https://gramps.discourse.group/c/gramps-connect/35):
  questions and ideas
- [Issues](https://github.com/dsblank/gramps-connect/issues): something
  broken, in the app or in this package

## Credits

Based on YunoHost's [example_ynh](https://github.com/YunoHost/example_ynh),
with thanks to [@romjeromealt](https://github.com/romjeromealt) for the
[first draft](https://github.com/romjeromealt/gramps-connect-yunohost).
