# frozen_string_literal: true

# Run inside Discourse's locked database migration, before the forum accepts requests.
state = PluginStore.new("umbrel_discourse")
placeholder = "forumadmin@umbrel.invalid"
mailbox = ENV["UMBREL_ADMIN_EMAIL"].to_s.strip.downcase.presence

User.transaction do
  id = state.get("bootstrap_user_id")
  admin = User.find_by(id: id) if id

  if id.nil? && !User.human_users.exists? && SiteSetting.has_login_hint?
    admin = User.create!(
      username: "forumadmin", email: placeholder, password: ENV.fetch("UMBREL_ADMIN_PASSWORD"),
      active: true, approved: true
    )
    admin.grant_admin!
    admin.change_trust_level!(1)
    admin.activate
    state.set("bootstrap_user_id", admin.id)
    SiteSetting.invite_only = true
    SiteSetting.external_system_avatars_url = "" # Generate letter avatars on the Umbrel.
  end

  # Only the initial placeholder can be replaced through Umbrel. An invalid or
  # already-used mailbox must not interrupt a forum restart.
  if mailbox && mailbox != placeholder && admin&.admin? && admin.email == placeholder
    if admin.update(email: mailbox)
      admin.activate
    else
      warn "Discourse could not set the administrator email. Check UMBREL_ADMIN_EMAIL in the app settings."
    end
  end
end
