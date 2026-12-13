# amber.rb.gemspec

require_relative './lib/Amber/VERSION'

class Gem::Specification
  def dependencies=(gems)
    gems.each{|gem| add_dependency(*gem)}
  end

  def development_dependencies=(gems)
    gems.each{|gem| add_development_dependency(*gem)}
  end
end

Gem::Specification.new do |spec|
  spec.name = 'amber.rb'
  spec.version = Amber::VERSION

  spec.summary = "Access the Amber API with Ruby."
  spec.description = "A Ruby client for Amber's API: a customer's sites, with their channels, and the current prices at a site, as objects."

  spec.author = 'thoran'
  spec.email = 'code@thoran.com'
  spec.homepage = 'https://github.com/thoran/amber'
  spec.license = 'MIT'

  spec.metadata = {
    'bug_tracker_uri' => 'https://github.com/thoran/amber/issues',
    'changelog_uri' => 'https://github.com/thoran/amber/blob/master/CHANGELOG',
    'source_code_uri' => 'https://github.com/thoran/amber',
    'documentation_uri' => 'https://github.com/thoran/amber/blob/master/README.md',
  }

  spec.require_paths = ['lib']
  spec.required_ruby_version = '>= 3.2'

  spec.files = [
    'amber.rb.gemspec',
    Dir['lib/**/*.rb'],
    Dir['test/**/*.{rb,json}'],
    'CHANGELOG',
    'Gemfile',
    'LICENSE',
    'Rakefile',
    'README.md',
  ].flatten

  spec.dependencies = [
    ['http.rb', '>= 1.7.0'],
  ]

  spec.development_dependencies = %w{
    logger
    rake
    minitest
    webmock
  }
end
