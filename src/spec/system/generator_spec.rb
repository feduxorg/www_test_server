require "rails_helper"

RSpec.describe "XHR generator", :js do
  before { sign_in create_user(:user) }

  it "sends the requested number of requests and lists the results" do
    visit "/test_server/generator/xhr"

    fill_in "url", with: "/test_server/string/plain"
    fill_in "count", with: "3"
    fill_in "timeout", with: "5000"
    click_button "start"

    expect(page).to have_css(".ts-result-row.ts-result-successfull-request", count: 3)
    within(first(".ts-result-row")) do
      expect(page).to have_content "/test_server/string/plain"
      expect(page).to have_content "ok"
    end
  end

  it "marks requests exceeding the timeout as failed" do
    visit "/test_server/generator/xhr"

    fill_in "url", with: "/test_server/streaming/plain?count=3&wait=500"
    fill_in "count", with: "1"
    fill_in "timeout", with: "100"
    click_button "start"

    expect(page).to have_css(".ts-result-row.ts-result-failed-request", text: "fail")
  end

  it "resets form and results" do
    visit "/test_server/generator/xhr?url=/test_server/string/plain&count=1"
    click_button "start"
    expect(page).to have_css(".ts-result-row")

    click_button "Reset"

    expect(page).to have_no_css(".ts-result-row")
    expect(page).to have_no_css("#result", visible: :visible)
  end

  it "repeats batches until stopped" do
    visit "/test_server/generator/xhr?url=/test_server/string/plain&count=1&timeout=2000"
    page.execute_script("document.querySelector('[data-controller=generator]').dataset.generatorRepeatDelayValue = '50'")
    check "repeat"
    click_button "start"

    expect(page).to have_css(".ts-result-row", minimum: 3)
    click_button "stop"
    settled = page.all(".ts-result-row").size
    sleep 0.3

    expect(page.all(".ts-result-row").size).to be <= settled + 1
    expect(find("#repeat")).not_to be_checked
  end

  it "opens a clone with the current values in a new window" do
    visit "/test_server/generator/xhr"
    fill_in "url", with: "/test_server/string/eicar"
    fill_in "count", with: "7"

    new_window = window_opened_by { click_button "clone" }

    within_window new_window do
      expect(page).to have_field "url", with: "/test_server/string/eicar"
      expect(page).to have_field "count", with: "7"
    end
  end
end
