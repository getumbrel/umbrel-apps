# The built-in Hermes's dashboard sign-in, known only to Murmur: a password,
# and the key that keeps Murmur signed in across Hermes restarts.
export APP_MURMUR_HERMES_PASSWORD="$(derive_entropy "${app_entropy_identifier}-hermes-password")"
export APP_MURMUR_HERMES_SECRET="$(derive_entropy "${app_entropy_identifier}-hermes-session-secret")"

# The key the Hermes Agent app's Webapp lets Murmur in with. Its exports.sh derives the same value
# from the same identifier, so Murmur has it without depending on that app. umbrelOS 1.x sources
# every app's exports.sh for every app: both define this one name, to the same value.
export APP_HERMES_AGENT_WEBAPP_KEY="$(derive_entropy "app-hermes-agent-seed-webapp-key")"
