source "https://rubygems.org"

gemspec

# CI sets STATSIG_TEST_JSON_VERSION to test against a specific json gem version.
json_version = ENV['STATSIG_TEST_JSON_VERSION'].to_s.strip
gem 'json', json_version unless json_version.empty?

# http 6 no longer pulls in rake transitively (via llhttp-ffi), so `bundle exec rake` needs it here.
gem 'rake'

# Match what Lovevery services lock, so the suite runs against connection_pool 3 and http 6.
gem 'connection_pool', '~> 3.0.2'
gem 'http', '6.0.4'

group :development, :test do
  gem 'webmock', '~> 3.13'
  gem 'minitest', '~> 5.14'
  gem 'minitest-reporters', '~> 1.6'
  gem 'minitest-suite', '~> 0.0.3'
  gem 'spy', '~> 1.0'
  gem 'mutex_m'
  gem 'sinatra'
  gem 'rackup' # Sinatra 4 no longer ships the rack server launcher
  gem 'puma'
  gem 'parallel_tests'
  gem 'simplecov', '~> 0.21'
  gem 'simplecov-lcov', '~> 0.7.0'
  gem 'simplecov-cobertura', '~> 2.1'
end
