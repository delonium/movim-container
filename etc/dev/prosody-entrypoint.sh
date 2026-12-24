# Configure TURN server if enabled by "galene" profile.
if getent hosts coturn; then
    export PROSODY_TURN_HOST=turn.movim.localhost
    export PROSODY_TURN_PORT=3478
    export PROSODY_TURN_SECRET=turn-localhost
fi

# Register default admin and user accounts.
prosodyctl register admin movim.localhost admin
prosodyctl register user movim.localhost user

# Run upstream entrypoint.
exec /usr/bin/tini -- /entrypoint.sh prosody -F
