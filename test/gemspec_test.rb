# test/gemspec_test.rb

require_relative './helper'

describe "amber.rb.gemspec" do
  let(:spec){Gem::Specification.load(File.expand_path('../amber.rb.gemspec', __dir__))}

  it "is a valid specification" do
    _(spec.validate).must_equal(true)
  end

  it "is named amber.rb" do
    _(spec.name).must_equal('amber.rb')
  end

  it "does not pin a date" do
    _(spec.date).must_equal(Gem::Specification.new.date)
  end

  it "takes its version from Amber::VERSION" do
    _(spec.version.to_s).must_equal(Amber::VERSION)
  end

  it "declares its runtime dependencies" do
    _(spec.runtime_dependencies.collect(&:name).sort).must_equal(%w{http.rb})
  end

  it "requires http.rb 1.7.0 or later, whose load file is lib/http.rb" do
    _(spec.runtime_dependencies.find{|dependency| dependency.name == 'http.rb'}.requirement.to_s).must_equal('>= 1.7.0')
  end

  it "declares its development dependencies" do
    _(spec.development_dependencies.collect(&:name).sort).must_equal(%w{logger minitest rake webmock})
  end

  it "ships the gemspec which names it, the Rakefile and the fixtures" do
    _(spec.files).must_include('amber.rb.gemspec')
    _(spec.files).must_include('Rakefile')
    _(spec.files).must_include('test/fixtures/sites.json')
    _(spec.files).must_include('test/fixtures/current_prices.json')
  end

  it "links the homepage and each metadata link to the repository" do
    links = [spec.homepage] + spec.metadata.values
    _(spec.metadata.keys.sort).must_equal(%w{bug_tracker_uri changelog_uri documentation_uri source_code_uri})
    links.each{|link| _(link).must_match(%r{\Ahttps://github\.com/thoran/amber(/|\z)})}
  end
end
