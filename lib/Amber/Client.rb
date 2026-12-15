# Amber/Client.rb
# Amber::Client

gem 'http.rb'
require 'http.rb'
require 'json'

require_relative './Error'

class Amber
  class Client
    API_HOST = 'api.amber.com.au'

    class << self
      def path_prefix
        '/v1'
      end
    end # class << self

    def sites
      response = get(path: '/sites')
      handle_response(response)
    end

    def prices(site_id:, start_date: nil, end_date: nil, resolution: nil)
      args = {startDate: start_date, endDate: end_date, resolution: resolution}.compact
      response = get(path: "/sites/#{site_id}/prices", args: args)
      handle_response(response)
    end

    def prices_current(site_id:, nxt: nil, previous: nil, resolution: nil)
      args = {next: nxt, previous: previous, resolution: resolution}.compact
      response = get(path: "/sites/#{site_id}/prices/current", args: args)
      handle_response(response)
    end

    def usage(site_id:, start_date:, end_date:)
      args = {startDate: start_date, endDate: end_date}
      response = get(path: "/sites/#{site_id}/usage", args: args)
      handle_response(response)
    end

    def renewables(state:, nxt: nil, previous: nil, resolution: nil)
      args = {next: nxt, previous: previous, resolution: resolution}.compact
      response = get(path: "/state/#{state}/renewables/current", args: args)
      handle_response(response)
    end

    attr_accessor\
      :api_token,
      :logger

    private

    def initialize(api_token: nil, logger: nil)
      @api_token = api_token
      @logger = logger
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
      "https://#{API_HOST}#{self.class.path_prefix}#{path}"
    end

    def headers
      {'Authorization' => "Bearer #{@api_token}"}
    end

    def do_request(verb:, path:, args: {})
      validate_args(api_token: @api_token)
      log_request(verb: verb, request_string: request_string(path), args: args) if use_logging?
      HTTP.send(verb.to_s.downcase, request_string(path), args, headers)
    end

    def get(path:, args: {})
      do_request(verb: 'GET', path: path, args: args)
    end

    def use_logging?
      !@logger.nil?
    end

    def log_args?(args)
      !args.values.all?(&:nil?)
    end

    def log_request(verb:, request_string:, args:)
      log_string = "#{verb} #{request_string}\n"
      if log_args?(args)
        log_string << "  Args: #{args}\n"
      end
      @logger.info(log_string)
    end

    def log_response(code:, message:, body:)
      log_string = "Code: #{code}\n"
      log_string << "Message: #{message}\n"
      log_string << "Body: #{body}\n"
      @logger.info(log_string)
    end

    def log_error(code:, message:, body:)
      log_string = "Code: #{code}\n"
      log_string << "Message: #{message}\n"
      log_string << "Body: #{body}\n"
      @logger.error(log_string)
    end

    def handle_response(response)
      if response.success?
        parsed_body = JSON.parse(response.body)
        log_response(code: response.code, message: response.message, body: response.body) if use_logging?
        parsed_body
      else
        log_error(code: response.code, message: response.message, body: response.body) if use_logging?
        raise Amber::Error.new(code: response.code, message: response.message, body: response.body)
      end
    end
  end
end
