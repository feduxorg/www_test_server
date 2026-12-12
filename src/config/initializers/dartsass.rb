# Compile app/assets/stylesheets/application.scss against the vendored
# Bootstrap SCSS. Bootstrap 5.3 still uses @import internally, so silence the
# deprecations coming from it (and our own @extend-based styles).
Rails.application.config.dartsass.build_options = [
  "--style=compressed",
  "--no-source-map",
  "--load-path=#{Rails.root.join("vendor/stylesheets/bootstrap")}",
  "--quiet-deps",
  "--silence-deprecation=import",
  "--silence-deprecation=global-builtin",
  "--silence-deprecation=color-functions"
]
