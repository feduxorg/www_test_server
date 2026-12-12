require "rails_helper"

RSpec.describe "User administration" do
  let!(:admin) { create_user(:admin, email: "admin@example.org") }

  describe "login" do
    it "signs in approved users" do
      post "/users/sign_in", params: { user: { email: "admin@example.org", password: UserHelpers::PASSWORD } }

      expect(response).to redirect_to "/"
      follow_redirect!
      expect(response.body).to include "admin@example.org"
    end

    it "rejects unapproved users" do
      create_user(email: "new@example.org", approved: false)

      post "/users/sign_in", params: { user: { email: "new@example.org", password: UserHelpers::PASSWORD } }
      follow_redirect!

      expect(response.body).to include "not been approved"
    end

    it "rejects wrong passwords with 422" do
      post "/users/sign_in", params: { user: { email: "admin@example.org", password: "wrong" } }

      expect(response).to have_http_status :unprocessable_content
    end

    it "signs out via DELETE" do
      sign_in admin

      delete "/users/sign_out"

      expect(response).to have_http_status :see_other
    end
  end

  it "is restricted to admins" do
    sign_in create_user(:user)

    get "/users"

    expect(response).to redirect_to "/"
  end

  describe "as admin" do
    before { sign_in admin }

    it "lists users without the anonymous user" do
      create_user(:guest, email: User::ANONYMOUS_EMAIL, approved: false)
      create_user(email: "someone@example.org")

      get "/users"

      expect(response.body).to include "someone@example.org"
      expect(response.body).not_to include ">anonymous<"
    end

    it "shows the configuration and user pages" do
      get "/configuration/index"
      expect(response).to have_http_status :ok

      get "/users/#{admin.id}"
      expect(response).to have_http_status :ok

      get "/users/new"
      expect(response).to have_http_status :ok

      get "/users/#{admin.id}/edit"
      expect(response).to have_http_status :ok
    end

    it "creates users" do
      role(:user)

      post "/users", params: { user: { email: "created@example.org", password: UserHelpers::PASSWORD, role_id: role(:user).id } }

      expect(User.find_by(email: "created@example.org")).to be_role(:user)
      expect(response).to have_http_status :see_other
    end

    it "re-renders invalid users with 422" do
      post "/users", params: { user: { email: "", password: "x" } }

      expect(response).to have_http_status :unprocessable_content
    end

    it "updates a user without touching the password" do
      user = create_user(email: "before@example.org")

      patch "/users/#{user.id}", params: { user: { email: "after@example.org", password: "" } }

      expect(user.reload.email).to eq "after@example.org"
      expect(user.valid_password?(UserHelpers::PASSWORD)).to be true
    end

    it "re-renders an invalid update with 422" do
      patch "/users/#{admin.id}", params: { user: { email: "" } }

      expect(response).to have_http_status :unprocessable_content
    end

    it "toggles approval and removability via PATCH" do
      user = create_user(approved: false)

      patch "/users/approve/#{user.id}"
      patch "/users/removable/#{user.id}"

      expect(user.reload).to be_approved
      expect(user).not_to be_removable
    end

    it "refuses to unapprove or delete the last admin" do
      patch "/users/approve/#{admin.id}"
      expect(flash[:alert]).to eq "Cannot unapprove last admin user"

      delete "/users/#{admin.id}"
      expect(flash[:alert]).to eq "Cannot delete last admin user"
      expect(admin.reload).to be_approved
    end

    it "refuses to modify the anonymous user" do
      anonymous = create_user(:guest, email: User::ANONYMOUS_EMAIL, approved: false)

      patch "/users/approve/#{anonymous.id}"
      expect(flash[:alert]).to eq "Cannot modify anonymous"

      patch "/users/removable/#{anonymous.id}"
      expect(flash[:alert]).to eq "Cannot modify anonymous"

      delete "/users/#{anonymous.id}"
      expect(flash[:alert]).to eq "Cannot modify anonymous"
    end

    it "hands files of deleted users to the anonymous user" do
      anonymous = create_user(:guest, email: User::ANONYMOUS_EMAIL, approved: false)
      user = create_user
      download = create_file_download(user: user)

      delete "/users/#{user.id}"

      expect(User.exists?(user.id)).to be false
      expect(download.reload.user).to eq anonymous
    end
  end
end
