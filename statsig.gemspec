# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name        = 'statsig'
  # The release version comes from BUNDLE_VERSION, which the publish workflow derives from
  # the release tag, so the published version can be ahead of sdkVersion in lib/statsig.rb.
  # sdkVersion deliberately stays at the upstream base version: it tells Statsig which
  # upstream code this fork is based on. The fallback below equals sdkVersion, because
  # test_version compares them.
  s.version     = ENV.fetch('BUNDLE_VERSION', '2.9.7')
  s.summary     = 'Statsig server SDK for Ruby'
  s.description = 'Statsig server SDK for feature gates and experimentation in Ruby'
  s.authors     = ['Statsig, Inc']
  s.email       = 'support@statsig.com'
  s.homepage    = 'https://github.com/lovevery-digital/statsig-ruby-sdk'
  s.license     = 'ISC'
  s.files       = Dir['lib/**/*']
  s.required_ruby_version = '>= 4.0'
  s.rubygems_version = '>= 2.5.0'
  s.metadata['allowed_push_host'] = 'https://rubygems.pkg.github.com/lovevery-digital'
  s.metadata['source_code_uri'] = 'https://github.com/lovevery-digital/statsig-ruby-sdk'
  s.metadata['github_repo'] = 'ssh://github.com/lovevery-digital/statsig-ruby-sdk'
  s.add_runtime_dependency 'user_agent_parser', '~> 2.18'
  s.add_runtime_dependency 'http', '>= 4.4', '< 7.0'
  s.add_runtime_dependency 'connection_pool', '>= 2.5.4', '< 4.0'
  s.add_runtime_dependency 'ip3country', '~> 0.2.1'
  s.add_runtime_dependency 'concurrent-ruby', '~> 1.1'
  s.add_runtime_dependency 'zlib', '>= 3.1', '< 4.0'
end
