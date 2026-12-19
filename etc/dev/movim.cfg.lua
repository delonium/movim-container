-- Global config
c2s_require_encryption = false
allow_unencrypted_plain_auth = true
authentication = "internal_plain"

pep_max_items = 10000
component_interfaces = { "*" } -- Make port 5347 available to container network
external_service_access = { "sfu.movim.localhost", "movim.localhost" }

-- Configure pubsub
Component "pubsub.movim.localhost" "pubsub"
pubsub_max_items = 10000
expose_publisher = true

-- Allow users of this Prosody instance to create nodes here.
server_user_role = "prosody:registered"

add_permissions = {
  ["prosody:admin"] = { "pubsub:service-admin" },
  ["prosody:registered"] = { "pubsub:create-node" }
}

-- Configure comments
Component "comments.movim.localhost" "pubsub"
pubsub_max_items = 10000
expose_publisher = true

-- Allow users of this Prosody instance to create nodes here.
server_user_role = "prosody:registered"

add_permissions = {
  ["prosody:admin"] = { "pubsub:service-admin" },
  ["prosody:registered"] = { "pubsub:create-node" }
}

-- Configure spaces
Component "spaces.movim.localhost" "pubsub"
pubsub_max_items = 10000
expose_publisher = true

-- Allow users of this Prosody instance to create nodes here.
server_user_role = "prosody:registered"

add_permissions = {
  ["prosody:admin"] = { "pubsub:service-admin" },
  ["prosody:registered"] = { "pubsub:create-node" }
}
