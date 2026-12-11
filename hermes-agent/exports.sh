# The key Murmur reaches Hermes's Webapp with. Murmur's exports.sh derives the same value from the
# same identifier, so both apps have it without depending on each other. umbrelOS 1.x sources
# every app's exports.sh for every app: both define this one name, to the same value.
export APP_HERMES_AGENT_WEBAPP_KEY="$(derive_entropy "app-hermes-agent-seed-webapp-key")"
