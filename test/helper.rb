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

def stub_sites(body: fixture('sites'))
  stub_request(:get, 'https://api.amber.com.au/v1/sites')
    .with(headers: {'Authorization' => "Bearer #{api_token}"})
    .to_return(body: body)
end

def stub_sites_failing(status:, body:)
  stub_request(:get, 'https://api.amber.com.au/v1/sites')
    .to_return(status: status, body: body)
end

def stub_prices_current(query: {}, body: fixture('current_prices'))
  stub_request(:get, "https://api.amber.com.au/v1/sites/#{site_id}/prices/current")
    .with(query: query, headers: {'Authorization' => "Bearer #{api_token}"})
    .to_return(body: body)
end

def stub_prices(query: {}, body: fixture('prices'))
  stub_request(:get, "https://api.amber.com.au/v1/sites/#{site_id}/prices")
    .with(query: query, headers: {'Authorization' => "Bearer #{api_token}"})
    .to_return(body: body)
end

def stub_usage(query: {'startDate' => '2023-06-17', 'endDate' => '2023-06-17'}, body: fixture('usage'))
  stub_request(:get, "https://api.amber.com.au/v1/sites/#{site_id}/usage")
    .with(query: query, headers: {'Authorization' => "Bearer #{api_token}"})
    .to_return(body: body)
end

def stub_renewables(state: 'vic', query: {}, body: fixture('renewables'))
  stub_request(:get, "https://api.amber.com.au/v1/state/#{state}/renewables/current")
    .with(query: query, headers: {'Authorization' => "Bearer #{api_token}"})
    .to_return(body: body)
end
