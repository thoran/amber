# test/Amber/Client_test.rb

require_relative '../helper'
require 'logger'
require 'stringio'

describe Amber::Client do
  let(:client){Amber::Client.new(api_token: api_token)}

  describe "#sites" do
    it "returns the sites as parsed JSON, asked for with the token as a bearer token" do
      stub_sites
      sites = client.sites
      _(sites.first['id']).must_equal(site_id)
      _(sites.first['channels'].collect{|channel| channel['identifier']}).must_equal(%w{E1 B1})
    end
  end

  describe "#prices" do
    it "returns the prices as parsed JSON" do
      stub_prices
      _(client.prices(site_id: site_id).collect{|price| price['type']}).must_equal(%w{ActualInterval CurrentInterval ForecastInterval})
    end

    it "passes start_date as startDate, end_date as endDate, and resolution as it is" do
      stub = stub_prices(query: {'startDate' => '2023-06-11', 'endDate' => '2023-06-17', 'resolution' => '5'})
      client.prices(site_id: site_id, start_date: '2023-06-11', end_date: '2023-06-17', resolution: 5)
      assert_requested(stub)
    end
  end

  describe "#prices_current" do
    it "returns the current prices as parsed JSON" do
      stub_prices_current
      _(client.prices_current(site_id: site_id).first['perKwh']).must_equal(31.47)
    end

    it "passes nxt as next, and previous and resolution as they are" do
      stub = stub_prices_current(query: {'next' => '2', 'previous' => '1', 'resolution' => '30'})
      client.prices_current(site_id: site_id, nxt: 2, previous: 1, resolution: 30)
      assert_requested(stub)
    end
  end

  describe "#usage" do
    it "returns the usage as parsed JSON" do
      stub_usage
      _(client.usage(site_id: site_id, start_date: '2023-06-17', end_date: '2023-06-17').collect{|usage| usage['channelIdentifier']}).must_equal(%w{E1 B1})
    end

    it "passes start_date as startDate and end_date as endDate" do
      stub = stub_usage(query: {'startDate' => '2023-06-11', 'endDate' => '2023-06-17'})
      client.usage(site_id: site_id, start_date: Date.new(2023, 6, 11), end_date: '2023-06-17')
      assert_requested(stub)
    end
  end

  describe "#renewables" do
    it "returns the state's renewables as parsed JSON" do
      stub_renewables
      _(client.renewables(state: 'vic').collect{|renewable| renewable['renewables']}).must_equal([41.2, 38.6, 35.9])
    end

    it "passes nxt as next, and previous and resolution as they are" do
      stub = stub_renewables(query: {'next' => '2', 'previous' => '1', 'resolution' => '30'})
      client.renewables(state: 'vic', nxt: 2, previous: 1, resolution: 30)
      assert_requested(stub)
    end
  end

  describe "#api_token" do
    it "is taken by a setter" do
      stub_sites
      client = Amber::Client.new
      client.api_token = api_token
      _(client.sites.first['id']).must_equal(site_id)
    end

    it "is taken by a block yielding the client" do
      stub_sites
      client = Amber::Client.new{|c| c.api_token = api_token}
      _(client.sites.first['id']).must_equal(site_id)
    end

    it "is named as missing when a request is made without it" do
      client = Amber::Client.new
      error = _{client.sites}.must_raise(ArgumentError)
      _(error.message).must_equal('api_token is missing.')
    end
  end

  describe "a failed request" do
    it "raises Amber::Error, with the status, the reason phrase and the body" do
      stub_sites_failing(status: [401, 'Unauthorized'], body: '<html></html>')
      error = _{client.sites}.must_raise(Amber::Error)
      _(error.code).must_equal('401')
      _(error.body).must_equal('<html></html>')
      _(error.message).must_equal('Unauthorized')
    end

    it "gives its message as to_s too, so as interpolating it keeps the message" do
      stub_sites_failing(status: [401, 'Unauthorized'], body: '')
      error = _{client.sites}.must_raise(Amber::Error)
      _(error.to_s).must_equal('Unauthorized')
    end

    it "raises a RuntimeError" do
      _(Amber::Error.ancestors).must_include(RuntimeError)
    end
  end

  describe "#logger" do
    it "is nil unless given" do
      _(client.logger).must_be_nil
    end

    it "is taken by the logger: keyword" do
      logger = Logger.new(StringIO.new)
      _(Amber::Client.new(api_token: api_token, logger: logger).logger).must_be_same_as(logger)
    end
  end

  describe "logging" do
    let(:log){StringIO.new}
    let(:client){Amber::Client.new(api_token: api_token, logger: Logger.new(log))}

    it "logs requests, with their args" do
      stub_prices_current(query: {'next' => '2'})
      client.prices_current(site_id: site_id, nxt: 2)
      _(log.string).must_include("GET https://api.amber.com.au/v1/sites/#{site_id}/prices/current")
      _(log.string).must_match(/Args: \{next: 2\}/)
    end

    it "logs no args where there are none" do
      stub_sites
      client.sites
      _(log.string).wont_include('Args:')
    end

    it "keeps the token out of the log" do
      stub_sites
      client.sites
      _(log.string).wont_include(api_token)
    end

    it "logs responses" do
      stub_sites
      client.sites
      _(log.string).must_match(/INFO -- : Code: 200/)
      _(log.string).must_match(/Body: \[/)
    end

    it "logs errors" do
      stub_sites_failing(status: [401, 'Unauthorized'], body: '')
      _{client.sites}.must_raise(Amber::Error)
      _(log.string).must_match(/ERROR -- : Code: 401\nMessage: Unauthorized/)
    end
  end
end
