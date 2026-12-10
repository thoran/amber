# test/helper.rb

# webmock's http_rb adapter's require 'http' finds http.rb's lib/http.rb,
# takes HTTP::VERSION for the http gem's, and crashes trying to
# monkey-patch an HTTP::Client which isn't there.
def skip_webmocks_http_rb_adapter
  gem 'webmock'
  $LOADED_FEATURES << File.join(
    Gem.loaded_specs['webmock'].full_gem_path,
    'lib/webmock/http_lib_adapters/http_rb_adapter.rb'
  )
end

skip_webmocks_http_rb_adapter

require 'minitest/autorun'
require 'minitest/spec'
require 'webmock/minitest'

$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'amber'

def api_token
  'test-api-token'
end

def site_id
  '01J0000000000000000000SITE'
end

def fixture(name)
  File.read(File.expand_path("fixtures/#{name}.json", __dir__))
end

def stub_sites
  stub_request(:get, 'https://api.amber.com.au/v1/sites')
    .with(headers: {'Authorization' => "Bearer #{api_token}"})
    .to_return(body: fixture('sites'))
end

def stub_prices_current(query: {})
  stub_request(:get, "https://api.amber.com.au/v1/sites/#{site_id}/prices/current")
    .with(query: query, headers: {'Authorization' => "Bearer #{api_token}"})
    .to_return(body: fixture('current_prices'))
end

# Site, Site::Channel and CurrentPrice keep what they load at class level, so each test starts them empty.
def empty_class_level_lists
  [Amber::Site, Amber::Site::Channel, Amber::CurrentPrice].each{|klass| klass.instance_variable_set(:@list, [])}
end
