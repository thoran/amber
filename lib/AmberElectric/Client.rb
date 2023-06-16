# AmberElectric/Client.rb
# AmberElectric::Client

gem 'http.rb'
require 'http.rb'
require 'json'

class AmberElectric
  class Client

    API_HOST = 'api.amber.com.au'

    def initialize(api_token:)
      @api_token = api_token
    end

    def sites
      path = "/v1/sites"
      do_request(request_string: request_string(path))
    end

    def prices_current(site_id:, nxt: nil, previous: nil, resolution: nil)
      path = "/v1/sites/#{site_id}/prices/current"
      params = {}
      params.merge!(next: nxt) if nxt
      params.merge!(previous: previous) if previous
      params.merge!(resolution: resolution) if resolution
      do_request(request_string: request_string(path), params: params)
    end

    private

    def request_string(path)
      "https://#{API_HOST}#{path}"
    end

    def do_request(request_string:, params: {}, headers: {})
      api_token = headers[:api_token] || @api_token
      headers.merge!(Authorization: "Bearer #{api_token}")
      response = HTTP.get(request_string, params, headers)
      JSON.parse(response.body)
    end
  end
end
