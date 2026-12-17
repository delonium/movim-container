<div align="center">
    <h1>Movim Container</h1>
    <img src="https://img.shields.io/github/v/release/delonium/movim-container?filter=!*-rev*&style=flat-square&label=Movim%20Release&color=%233D36C0">
    <a href="https://github.com/delonium/movim-container/actions/workflows/stable.yml">
        <img src="https://img.shields.io/github/actions/workflow/status/delonium/movim-container/stable.yml?style=flat-square&label=Latest">
    </a>
    <a href="https://github.com/delonium/movim-container/actions/workflows/master.yml">
        <img src="https://img.shields.io/github/actions/workflow/status/delonium/movim-container/master.yml?branch=main&style=flat-square&label=Master">
    </a>
</div>

## About

Movim is a distributed social network built on the XMPP protocol. This repository packages Movim as an OCI container that can be deployed with Docker and Podman.

* **Movim Website**: [movim.eu](https://movim.eu)
* **Movim Repository**: [github.com/movim/movim](https://github.com/movim/movim)
* **Support Chatroom**: [movim@conference.movim.eu](xmpp:movim@conference.movim.eu)

## Architecture Overview

Movim requires at the minimum a *webserver*, *PHP process manager (php-fpm)*, *database*, and *XMPP server*. New in version 0.35, *[Galene](#galene)* can also be used for scalable conference calls. This container image packages a webserver, php-fpm, and Galene alongside the Movim source. A [compose file](#compose-file) is provided to showcase a basic deployment **without an XMPP server**.

> [!NOTE]
> Movim does not include an XMPP server. If you wish to self-host Movim with an account under your own domain, consider hosting an XMPP server like [ejabberd](https://ejabberd.im/) (recommended) or [Prosody](https://prosody.im/).

If you are hosting an XMPP server, please check out the [Movim Wiki](https://github.com/movim/movim/wiki) for configuring your server to support all of Movim's features.

## Supported Platforms

* `amd64`
* `arm64`

## Deployment

### Compose File

See the [compose.yaml](compose.yaml) file for a commented compose example with a Postgres database.

### Podman Quadlets

See the [Podman Quadlets README](etc/podman-quadlet/README.md) for a collection of sample configuration files.

## Quickstart

### Prerequisites

1. You need a registered XMPP account to log into. Here are a few options:
   - **Creating an account on a public provider.** The Movim project itself hosts an XMPP server with open registration: you can create an account on Movim's [public instance](https://mov.im/login). You can also choose from a list of public providers [here](https://providers.xmpp.net/).
   - **Self-hosting.** The [Full Setup](#full-setup) section does not cover this yet, but a configuration note which references relevant documentation is included.

2. You need either Podman or Docker installed. Both are readily available on all the main Linux distributions. Check out the [Podman](https://podman.io/docs/installation) or [Docker](https://docs.docker.com/engine/install/) installation instructions for your OS.

   - In order to deploy a compose file with Podman, you need to install a [compose provider](https://docs.podman.io/en/latest/markdown/podman-compose.1.html) like [`podman-compose`](https://github.com/containers/podman-compose#installation).

3. If you are hosting a publicly-reachable instance, you need an A/AAAA DNS record for the domain which will serve Movim. In this case, a reverse proxy that terminates TLS should also be configured. The [Full Setup](#full-setup) section includes advice for setting up [Caddy](https://caddyserver.com/) as a reverse proxy.

### Local Testing

> [!WARNING]
> Movim requires a real domain name with TLS to function fully. Testing on your local machine may have degraded behavior, but it will work enough to do most tasks and to get a feel of Movim.

You can try Movim locally on your machine before committing to a full setup.  

<details>
<summary>Show Steps</summary>

Using the provided `compose.yaml` file without changes will launch Movim in **testing mode** with **no mounted volumes** (which means data will not persist between restarts).

Either clone this repository or download the [compose.yaml](compose.yaml) file, then run:

    podman compose up -d

After a few moments, you can access Movim in your browser at the following URL:

    https://127.0.0.1:8443

Note that testing mode uses a self-signed certificate, so you need to accept the security warning in your browser before opening the url.

</details>

### Full Setup

> [!NOTE]
> As the notice above states, the deployment files in this repository do **not** include an XMPP server (*yet*). Both [ejabberd](https://docs.ejabberd.im/CONTAINER/) and [Prosody](https://prosody.im/doc/docker) have container documentation for reference if you're interested in self-hosting an XMPP server. Below, the steps apply to deploying the Movim client **only**.

The [compose.yaml](compose.yaml) file has commented-out snippets for a minimal, production-ready setup. When changing the file, be sure to:

1. Include or change the configuration mentioned in each `IMPORTANT` comment. Most notably, you should include the named volumes for data persistence.
2. Set up a reverse proxy to terminate TLS since the container will listen on HTTP in production mode. A minimal Caddy sample can be uncommented. If you use the sample, put this basic [Caddyfile](etc/reverse-proxy/caddy/Caddyfile) at `./config/Caddyfile` and change the domain of the site block.
3. Open the standard web ports 80/tcp and 443/tcp in your firewall.

Once the compose file is changed, run the command below to deploy:

    podman compose up -d

You can watch the Movim and Caddy logs with:

    podman compose logs -f

If all went well, you should see Caddy provision your TLS certificate and Movim launch its workers right after a few webserver config snippets (which you can ignore). To open your instance, go to url configured as your `DAEMON_URL` in a browser.

### Next Steps

Great, this part assumes you've finished either the [Local Testing](#local-testing) or [Full Setup](#full-setup) section above. 

After logging in with a user for the first time, you can make the account an instance admin with the following [container command](#container-commands):

    podman compose exec movim php daemon.php setAdmin user@example.com

## Tags and Versioning

| Tag | Description |
| --- | --- |
| latest | The latest stable release |
| v0.34.1 | Pinned stable release |
| master | Built upon each commit to the development branch |

This repository's container tags are kept in sync with changes in the upstream [Movim repository](https://github.com/movim/movim). Release notes contain changes to the container image between Movim stable releases.

See the [Advanced Tagging](#advanced-tagging) section for dated master tags, revision tags, and the image retention policy.

> [!NOTE]
> The retention policy has specific guidance for `master` tag pinning, see the [Master Pinning](#master-pinning) subsection for more information.

## Configuration

The Movim repository provides a [.env.example](https://github.com/movim/movim/blob/master/.env.example) configuration file, but this container only requires a subset of them.

The following environment variables should be configured:
| Variable | Default |
| --- | --- |
| `DB_HOST` | **required** |
| `DB_PORT` | `5432` |
| `DB_PASSWORD` | **required** |
| `DB_DATABASE` | `movim` |
| `DB_USERNAME` | `movim` |
| `DB_DRIVER` | `pgsql` |
| `DAEMON_URL` | **required** |
| `DAEMON_DEBUG` | `false` |
| `DAEMON_VERBOSE` | `false` |

> [!TIP]
> See the comments in the example [compose.yaml](compose.yaml) file for reference on how to do this in a compose file.

> [!WARNING]
> In production, the Movim container should be served by a reverse proxy that handles TLS.

### Galene

Movim uses [Galene](https://galene.org/) for scalable conference calls. This container includes the Galene binary, in order to use it you need to:

1. Follow the setup documentation for your XMPP server in [GALENER.md](https://github.com/movim/movim/blob/master/doc/GALENER.md#setting-up-galener).
2. Set these environment variables: `GALENER_XMPP_HOST`, `GALENER_XMPP_IP`, `GALENER_XMPP_PORT`, and `GALENER_XMPP_PASSWORD`.

Also, the [Galene install guide](https://galene.org/galene-install.html#run-galene-on-the-server) recommends adjusting the ulimit soft/hard limit for the number of open file descriptors to `65536`. Both the sample [compose.yaml](compose.yaml) and [Podman Quadlet files](etc/podman-quadlet/README.md) include this recommendation for reference.

> [!TIP]
> Use the `php daemon.php galener status` [container command](#container-commands) to verify your configuration is working.

### Container-Only Environment Variables

#### General

`TESTING_MODE` **(not set by default)**

If not empty, the Movim container is ran with a self-signed certificate for local testing and its web server will listen on port `443` instead of `80`. Also, the following environment variables are set with the given values, unless otherwise specified by the user already:
* `DAEMON_URL=https://127.0.0.1:8443`
* `DAEMON_DEBUG=true`
* `DAEMON_VERBOSE=true`

`CHOWN_DATA` **(default: `1`)**

If set to `1`, the container will check the ownership of its data directories (see the [Data Persistence](#data-persistence) section) and chown them recursively as necessary. This is mainly useful for mounting data from an existing Movim installation.

`DB_PASSWORD_FILE` **(not set by default)**

This should be a path to a [secrets file](https://docs.docker.com/compose/how-tos/use-secrets/) mounted in the container with the [secrets](https://docs.docker.com/reference/compose-file/container-spec/#secrets) attribute. If set, the contents of the file referenced will populate the `DB_PASSWORD` environment variable.

#### Tweaks

You can adjust common PHP and NGINX configuration options.

<details>
<summary>Tweak Variables</summary>
    
| Variable | Default |
| --- | --- |
| `PHP_MEMORY_LIMIT` | `256M` |
| `PHP_UPLOAD_MAX_FILESIZE` | `100M` |
| `PHP_POST_MAX_SIZE` | `100M` |
| `PHP_OPCACHE_MEMORY` | `256` |
| `PHP_FPM_PM_CONTROL` | `dynamic` |
| `PHP_FPM_PM_MAX_CHILDREN` | `20` |
| `PHP_FPM_PM_START_SERVERS` | `2` |
| `PHP_FPM_PM_MIN_SPARE_SERVERS` | `1` |
| `PHP_FPM_PM_MAX_SPARE_SERVERS` | `3` |
| `PHP_FPM_PM_MAX_REQUESTS` | `500` |
| `NGINX_CLIENT_MAX_BODY_SIZE` | `100M` |

</details>

#### Convenience Tweaks

`MOVIM_UPLOAD_MAX_FILESIZE` **(not set by default)**

If not empty, configures both NGINX and PHP with a maximum uploaded file size. This is the same as setting the following tweaks to the same value: `PHP_UPLOAD_MAX_FILESIZE`, `PHP_POST_MAX_SIZE`, and `NGINX_CLIENT_MAX_BODY_SIZE`.

For example, if you wish to only allow file uploads under 80MB, set this tweak to `80M`.

## Data Persistence

The following paths in the container should be mounted in a named volume or bind mounted on the host system:

| Path | Usage |
| --- | --- |
| `/var/www/movim/cache` | Internal cache (templates and other system files) |
| `/var/www/movim/log` | PHP logs |
| `/var/www/movim/public/cache` | Public caches (pictures, CSS, Javascript, etc.) |
| `/var/www/movim/public/images` | Profile pictures and banners |
| `/var/www/movim/public/emojis` | Custom emoji packs |
| `/var/cache/picture_proxy` | [Picture proxy cache](https://github.com/movim/movim/blob/master/INSTALL.md#73-picture-proxy-cache) storage |

> [!TIP]
> See the comments in the example [compose.yaml](compose.yaml) file for reference on how to do this in a compose file.

### Mounting Existing Data

If you wish to mount data from an existing Movim installation, the Movim root is under `/var/www/movim` in the container. Each of the data directories in your Movim installation root should be bind-mounted to the respective container data directories described in the table above. For example, if your Movim installation is installed under `/path-to/movim`, you should bind mount the `public/cache` directory with:

    /path-to/movim/public/cache:/var/www/movim/public/cache 

and so on for each data directory.

Note that this container is based on Debian and runs Movim as the `www-data` user with uid/gid `33:33`. The container will automatically correct ownership as necessary upon startup (see the `CHOWN_DATA` variable in the [Configuration section](#container-only-environment-variables)).

You can disable `CHOWN_DATA` by setting it to `0` if you wish to correct the ownership of bind mounts manually.

## Maintenance

### Container Commands

You can run Movim daemon commands by using `exec` on the running container. For example, here is how you can set an admin:

    podman exec movim php daemon.php setAdmin <JID>

Where `podman` can be equivalently replaced with `docker`.

## Advanced Tagging

### Dated Master Tags

There are also dated master tags that look like `master-YYYYMMDD`. These will only be published if the Movim repository has changed since the latest dated master tag.

### Revision Tags

This repository tags releases based on how and when the Movim repository tags releases. The only time release tags diverge is when a previously-built stable release is rebuilt with the latest changes from this repository. When this happens, a revision tag is published and the corresponding stable tag in the container registry is also updated.

Revision tags look like this: `v0.34.1-revN`, where `N` is the incremented revision number.

For the sake of pinning, the first build of a stable release has revision number `0`.

### Branch Tags

Tags prefixed with `br-` represent development container images built from a specific branch from *this* repository.

### Image Retention Policy

This repository always keeps stable version tags, revision tags, and the `master` tag.

The following other policies apply:
| Tag | Retention |
|---|---|
| Dated master tags | Only the 30 most recent ones are kept |
| Branch tags | Removed if older than 2 weeks |

#### Master Pinning

The `master` tag can be pinned by digest, but this digest will only persist as long as its corresponding dated tag does. As such, if you wish to update your instance only after reviewing changes on Movim's development branch, doing so with the dated master tags themselves, instead of using a `master` digest, may be preferable. The dated master tags allow easy reference to see if they exist in the container registry.

Here is the rule of thumb: if you pin your instance to the latest dated master tag at the moment, **update the pin within 30 days to avoid referencing a pruned container image**.

## Odds and Ends

### Contributing to Movim

You can deploy your own Movim checkout by following the general advice in the [Mounting Existing Data](#mounting-existing-data) section.

    git clone https://github.com/my-user/movim.git my-movim
    cd my-movim
    git checkout -b my-changes

Where `https://github.com/my-user/movim.git` is your fork of Movim. 

Next, ensure your fork is up-to-date and pull the latest `master` tag. 

Then, in your [compose.yaml](compose.yaml) file:
```
volumes:
  - ./my-movim/src:/var/www/movim/src
  - ./my-movim/app:/var/www/movim/app
  # And so on for each directory you make changes in...
```
