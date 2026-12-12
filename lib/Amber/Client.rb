# Amber/Client.rb
# Amber::Client

gem 'http.rb'
require 'http.rb'
require 'json'

require_relative './Error'

class Amber
  class Client
    API_HOST = 'api.amber.com.au'

    attr_accessor :api_token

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

    def initialize(api_token: nil)
      @api_token = api_token
      yield(self) if block_given?
    end

    def validate_args(args)
      missing_args = []
      args.each do |arg_name, value|
        missing_args << arg_name unless value
      end
      return if missing_args.empty?
      aggregate_error = missing_args.join(', ')
      copula = missing_args.count > 1 ? 'are' : 'is'
      raise ArgumentError, "#{aggregate_error} #{copula} missing."
    end

    def request_string(path)
      "https://#{API_HOST}#{path}"
    end

    def do_request(request_string:, params: {})
      validate_args(api_token: @api_token)
      response = HTTP.get(request_string, params, {Authorization: "Bearer #{@api_token}"})
      raise Amber::Error.new(code: response.code, message: response.message, body: response.body) unless response.success?
      JSON.parse(response.body)
    end
  end
end
