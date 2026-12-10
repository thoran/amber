# test/amber_test.rb

require_relative './helper'

describe Amber do
  let(:amber){Amber.new(api_token: api_token)}

  before do
    empty_class_level_lists
  end

  describe "#sites" do
    it "returns the sites as Sites" do
      stub_sites
      _(amber.sites.collect(&:id)).must_equal([site_id])
    end
  end

  describe "#prices_current" do
    it "returns the current prices as CurrentPrices" do
      stub_prices_current
      _(amber.prices_current(site_id: site_id).collect(&:per_kwh)).must_equal([31.47])
    end

    it "passes nxt, previous and resolution on" do
      stub = stub_prices_current(query: {'next' => '2', 'previous' => '1', 'resolution' => '30'})
      amber.prices_current(site_id: site_id, nxt: 2, previous: 1, resolution: 30)
      assert_requested(stub)
    end
  end

  describe "AmberElectric" do
    it "is Amber, under its name before 0.2.0" do
      _(AmberElectric).must_be_same_as(Amber)
      _(AmberElectric::Site).must_be_same_as(Amber::Site)
    end
  end
end
