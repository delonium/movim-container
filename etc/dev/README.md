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
