# Tag an example with :production_errors to get the error pages production
# users see (exceptions app) instead of the detailed debug page.
RSpec.configure do |config|
  config.around(:each, :production_errors) do |example|
    env_config = Rails.application.env_config
    original = env_config.slice("action_dispatch.show_exceptions", "action_dispatch.show_detailed_exceptions")
    env_config["action_dispatch.show_exceptions"] = :all
    env_config["action_dispatch.show_detailed_exceptions"] = false
    example.run
  ensure
    env_config.merge!(original)
  end
end
