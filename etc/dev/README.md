# Local Movim Development Environment

The compose files in this directory provide an easy way to deploy a complete Movim environment for development and testing.

## Compose Files

The following compose files are provided:
| File | Description |
| --- | --- |
| [compose.yaml](compose.yaml) | Base compose file. Deploys **Movim** (without Galene), **Postgres**, and **Prosody**. |
| [compose.galene.yaml](compose.galene.yaml) | Override compose file. Deploys **coturn** and configures Movim for Galene and Prosody with a TURN server. |

## Deployment

To bring up the stack:

    podman compose up -d

To bring down the stack and remove all named volumes:

    podman compose down -v

To bring up the stack with an override compose file:

    podman compose -f compose.yaml -f compose.galene.yaml up -d

Then, bringing the stack down:

    podman compose -f compose.yaml -f compose.galene.yaml down -v

The Movim container is started with testing mode, so it can be reached at `https://127.0.0.1:8443`. Then, you can log in with the admin XMPP account with JID: `admin@movim.localhost`, and password: `admin`.

### Deploying Your Own Checkout

You can deploy your own Movim checkout by following the general advice in the [Mounting Existing Data](../../README.md#mounting-existing-data) section of the repo README.

    git clone https://github.com/my-user/movim.git my-movim
    cd my-movim
    git checkout -b my-changes

Where `https://github.com/my-user/movim.git` is your fork of Movim. 

Next, ensure your fork is up-to-date and pull the latest `master` tag. 

Then, in the [compose.yaml](compose.yaml) file under the `movim` service:
```
volumes:
  - ./my-movim/src:/var/www/movim/src
  - ./my-movim/app:/var/www/movim/app
  # And so on for each directory you make changes in...
```

## Configured Services

Prosody is configured with the following components:
| Component | Type |
| --- | --- |
| `movim.localhost` | Virtual host |
| `pubsub.movim.localhost` | Pubsub |
| `comments.movim.localhost` | Pubsub for comments in blogs |
| `spaces.movim.localhost` | Pubsub for spaces |
| `muc.movim.localhost` | MUC |
| `sfu.movim.localhost` | Galener external component |

The following XMPP accounts are also provisioned:
| JID | Password | Notes |
| --- | --- | --- |
| `admin@movim.localhost` | `admin` | Configured as a virtual host admin  |
| `user@movim.localhost` | `user` | - |
