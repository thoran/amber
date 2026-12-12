# test/Amber/Client_test.rb

require_relative '../helper'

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
end
