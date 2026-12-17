# Kimai allows up to 60 characters. Keep the initial login separate from the database password.
export APP_KIMAI_ADMIN_PASSWORD="$(derive_entropy "${app_entropy_identifier}-admin-password" | head -c 40)"
