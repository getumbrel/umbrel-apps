# frozen_string_literal: true

# Mounted into db/seeds, so Mastodon runs it once when it creates the
# database. Creates the owner account shown in Umbrel.
password = ENV.fetch('UMBREL_OWNER_PASSWORD', '')

if password.present?
  account = Account.where(username: 'umbrel', domain: nil).first_or_initialize(username: 'umbrel')
  account.save(validate: false)

  # Validation is skipped because Mastodon can't look up mail servers for umbrel.local
  user = User.where(email: 'umbrel@umbrel.local').first_or_initialize(
    email: 'umbrel@umbrel.local',
    password: password,
    password_confirmation: password,
    confirmed_at: Time.now.utc,
    role: UserRole.find_by(name: 'Owner'),
    account: account,
    agreement: true,
    approved: true,
    bypass_registration_checks: true
  )
  user.save!(validate: false)
  # Mastodon resets approved on create when sign-ups are closed
  user.approve!
end
