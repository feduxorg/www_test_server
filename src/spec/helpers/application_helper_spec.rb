require "rails_helper"

RSpec.describe ApplicationHelper do
  def titles_for(user)
    without_partial_double_verification do
      allow(helper).to receive(:policy) { |record| Pundit.policy!(user, record) }
    end
    helper.navigation_sections.map(&:title)
  end

  it "shows public sections to guests" do
    expect(titles_for(nil)).to eq ["String", "Streaming", "Static", "Reflectors", "File Uploader", "File Downloader", "Active Content"]
  end

  it "adds generator and meta information for users" do
    titles = titles_for(create_user(:user))

    expect(titles.first).to eq "Generators"
    expect(titles.last).to eq "Meta Information"
  end
end
