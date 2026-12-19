set -e

# Register default admin and user accounts.
prosodyctl register admin movim.localhost admin
prosodyctl register user movim.localhost user

# Run upstream entrypoint.
exec /usr/bin/tini -- /entrypoint.sh prosody -F
