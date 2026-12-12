require "capybara/cuprite"

# Headless Chrome via the DevTools protocol (no chromedriver needed).
# BROWSER_PATH is set in the Docker test images.
#
# Note: Rails knows :cuprite natively and re-registers the Capybara driver
# inside `driven_by`, so all options must be passed there (a separate
# Capybara.register_driver would be overwritten).
CUPRITE_OPTIONS = {
  browser_path: ENV["BROWSER_PATH"],
  browser_options: { "no-sandbox" => nil, "disable-dev-shm-usage" => nil },
  process_timeout: 30,
  timeout: 15,
  js_errors: true,
  headless: ENV["HEADLESS"] != "false"
}.compact

Capybara.default_max_wait_time = 5
Capybara.server = :puma, { Silent: true }

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  config.before(:each, :js, type: :system) do
    driven_by :cuprite, screen_size: [1400, 1000], options: CUPRITE_OPTIONS.deep_dup
  end
end

# System specs render the real stylesheet: compile it once per run so a stale
# app/assets/builds/application.css can never hide or show the wrong things.
RSpec.configure do |config|
  config.before(:suite) do
    examples = RSpec.world.filtered_examples.values.flatten
    if examples.any? { |e| e.metadata[:type] == :system }
      system("bin/rails", "dartsass:build", exception: true, out: File::NULL)
    end
  end
end
