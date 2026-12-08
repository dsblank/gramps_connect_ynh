This package runs Gramps Connect in a **Docker container** (the official "tiny-host" image). If Docker isn't installed yet, Debian's `docker.io` package is installed with it; if your server already runs Docker (for example Docker CE), that one is used.

Gramps Connect needs **a domain or subdomain of its own** (for example `family.example.com`): it can't be installed under a path such as `example.com/gramps`.

It needs about **1 GB of RAM** (768 MB at the very least) and 1 GB of disk, plus room for your trees and photos.
