ENV["RAILS_ENV"] ||= "test"
require File.expand_path("../../config/environment", __dir__)

require "rspec/expectations"
require "capybara/rails"
require "capybara/cucumber"
require 'cucumber/rails'
require "active_support/testing/time_helpers"

World(Rails.application.routes.url_helpers)
World(ActiveSupport::Testing::TimeHelpers)

LIMPAR_BANCO = "TRUNCATE campi, funcionarios, grupos_tarifarios, estudantes RESTART IDENTITY CASCADE"

Before do
  ActiveRecord::Base.connection.execute(LIMPAR_BANCO)
end

After do
  travel_back
  ActiveRecord::Base.connection.execute(LIMPAR_BANCO)
end
