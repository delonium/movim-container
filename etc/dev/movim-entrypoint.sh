# Configure Galener if TURN server is enabled by "galene" profile.
if getent hosts coturn; then
    export GALENER_XMPP_HOST=sfu.movim.localhost
    export GALENER_XMPP_IP=prosody
    export GALENER_XMPP_PORT=5347
    export GALENER_XMPP_PASSWORD=sfu-localhost
fi

# Run upstream entrypoint.
exec /init
