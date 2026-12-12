module UserHelpers
  PASSWORD = "Sup3r-Secret!".freeze

  def role(name)
    Role.find_or_create_by!(name: name.to_s)
  end

  def create_user(role_name = :user, email: nil, approved: true, **attrs)
    User.create!(
      email: email || "#{role_name}-#{SecureRandom.hex(4)}@example.org",
      password: PASSWORD,
      role: role(role_name),
      approved: approved,
      **attrs
    )
  end

  def create_file_download(label: "label-#{SecureRandom.hex(4)}", content: "download me\n",
                           filename: "download.txt", content_type: "text/plain", user: nil)
    TestServer::FileDownload.create!(
      label: label,
      user: user,
      file: { io: StringIO.new(content), filename: filename, content_type: content_type }
    )
  end
end

RSpec.configure do |config|
  config.include UserHelpers
end
