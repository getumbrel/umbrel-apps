# The Mosquitto app's password (the same value umbrelOS shows as Mosquitto's default credentials)
export APP_ZIGBEE2MQTT_MQTT_PASSWORD="$(derive_entropy "app-mosquitto-seed-APP_PASSWORD")"
