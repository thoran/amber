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
end
