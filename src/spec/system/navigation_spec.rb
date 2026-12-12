require "rails_helper"

RSpec.describe "Navigation and Hotwire behavior", :js do
  it "opens a navigation dropdown (Bootstrap JS via importmap)" do
    visit "/"

    click_link "String"

    expect(page).to have_link "Plain", visible: :visible
  end

  it "executes the inline JavaScript of the active content page" do
    visit "/test_server/active_content"

    accept_alert("Hello World") { click_link "JavaScript" }
  end

  it "logs in and out with Turbo (DELETE + confirm)" do
    create_user(:admin, email: "admin@example.org")

    visit "/users/sign_in"
    fill_in "E-Mail-Address", with: "admin@example.org"
    fill_in "Password", with: UserHelpers::PASSWORD
    click_button "Login"
    expect(page).to have_content "admin@example.org"

    accept_confirm("Really want to logout?") { click_link "Logout" }

    expect(page).to have_link "Login"
  end

  it "uploads a file and shows checksums" do
    visit "/test_server/file_uploader/upload"
    attach_file "test_server_file_upload_uploaded_file", Rails.root.join("spec/fixtures/file_uploader/file.bin")
    check "test_server_file_upload_checksum_calculation"
    click_button "upload"

    expect(page).to have_content "SHA256"
    expect(page).to have_content "file.bin"
  end

  it "deletes a file download after confirmation" do
    allow_any_instance_of(TestServer::VirusDetector).to receive(:use) { |_, file| file.virus_id = "No virus found" }
    sign_in create_user(:user)
    create_file_download(label: "to-delete")

    visit "/test_server/file_downloads"
    accept_confirm { click_link "Delete" }

    expect(page).to have_content "File was successfully destroyed."
    expect(page).to have_no_content "to-delete"
  end
end
