# frozen_string_literal: true

require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"

Bundler.require(*Rails.groups)

module MisPesos
  class Application < Rails::Application
    config.load_defaults(8.1)

    config.autoload_lib(ignore: ["assets", "tasks"])

    config.time_zone = "Madrid"
    config.i18n.default_locale = :es
    config.assets.excluded_paths << Rails.root.join("app", "assets", "tailwind")
    config.action_view.field_error_proc = ->(html_tag, _instance) { html_tag }
  end
end
