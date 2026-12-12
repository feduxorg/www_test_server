# Idempotent seeds: roles, the initial admin and the anonymous user that owns
# files of deleted users.
#
# Override the admin credentials with ADMIN_EMAIL / ADMIN_PASSWORD.
Role::NAMES.each { |name| Role.find_or_create_by!(name: name) }

User.find_or_create_by!(email: ENV.fetch("ADMIN_EMAIL", "admin@example.org")) do |user|
  user.password = ENV.fetch("ADMIN_PASSWORD", "*Test123")
  user.role = Role.find_by!(name: "admin")
  user.approved = true
end

User.find_or_create_by!(email: User::ANONYMOUS_EMAIL) do |user|
  user.password = SecureRandom.hex(32)
  user.role = Role.find_by!(name: "guest")
  user.approved = false
  user.removable = false
end
