require 'simplecov'

SimpleCov.start 'rails' do
  add_filter '/spec/'
  add_filter '/config/'
  add_filter '/app/javascript/'
  add_filter '/app/helpers/'
  add_filter '/app/mailers/'
  add_filter '/app/jobs/'
  add_filter '/app/channels/'
  add_filter '/app/models/application_record.rb'

  minimum_coverage 98
  minimum_coverage_by_file 95
end

ENV['RAILS_ENV'] ||= 'test'

require_relative '../config/environment'
require 'rspec/rails'

Dir[Rails.root.join('spec', 'support', '**', '*.rb')].sort.each { |f| require f }

RSpec.configure do |config|
  config.fixture_paths = [Rails.root.join('spec', 'fixtures')]
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  # Show 10 slowest tests
  config.profile_examples = 10
end
