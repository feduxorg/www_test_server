require "rails_helper"

RSpec.describe User do
  it "gets the 'user' role by default" do
    role(:user)
    user = described_class.create!(email: "new@example.org", password: UserHelpers::PASSWORD)

    expect(user).to be_role(:user)
    expect(user).not_to be_approved
    expect(user).to be_removable
  end

  it "validates email presence, uniqueness and password length" do
    create_user(email: "taken@example.org")

    expect(described_class.new(email: "", password: UserHelpers::PASSWORD)).not_to be_valid
    expect(described_class.new(email: "TAKEN@example.org", password: UserHelpers::PASSWORD)).not_to be_valid
    expect(described_class.new(email: "short@example.org", password: "short")).not_to be_valid
  end

  it "allows updates without changing the password" do
    user = create_user
    reloaded = described_class.find(user.id)

    expect(reloaded.update(email: "changed@example.org")).to be true
  end

  it "toggles approval and removability" do
    user = create_user(approved: false)

    user.toggle_approve
    user.toggle_removable

    expect(user).to be_approved
    expect(user).not_to be_removable
  end

  it "only lets approved users sign in" do
    expect(create_user(approved: true)).to be_active_for_authentication
    unapproved = create_user(approved: false)

    expect(unapproved).not_to be_active_for_authentication
    expect(unapproved.inactive_message).to eq :not_approved
  end

  it "knows the anonymous user and the last admin" do
    admin = create_user(:admin)
    anonymous = create_user(:guest, email: User::ANONYMOUS_EMAIL, approved: false)

    expect(described_class.anonymous).to eq anonymous
    expect(anonymous).to be_anonymous
    expect(described_class.all_but_anonymous).to contain_exactly(admin)
    expect(admin).to be_last_admin

    create_user(:admin)
    expect(admin).not_to be_last_admin
  end

  it "returns false for role? without a role" do
    expect(described_class.new.role?(:admin)).to be false
  end

  it "keeps uploaded files when the user is deleted" do
    user = create_user
    download = create_file_download(user: user)

    user.destroy!

    expect(download.reload.user).to be_nil
  end
end
