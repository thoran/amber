# test/amber_test.rb

require_relative './helper'

describe Amber do
  let(:amber){Amber.new(api_token: api_token)}

  describe "#sites" do
    it "returns the sites as Sites" do
      stub_sites
      _(amber.sites.collect(&:id)).must_equal([site_id, '01J000000000000000000SITE2'])
    end
  end

  describe "#prices" do
    it "returns the prices as Prices" do
      stub_prices
      _(amber.prices(site_id: site_id).collect(&:per_kwh)).must_equal([29.83, 31.47, 33.02])
    end

    it "passes start_date, end_date and resolution on" do
      stub = stub_prices(query: {'startDate' => '2023-06-11', 'endDate' => '2023-06-17', 'resolution' => '30'})
      amber.prices(site_id: site_id, start_date: Date.new(2023, 6, 11), end_date: Date.new(2023, 6, 17), resolution: 30)
      assert_requested(stub)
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

  describe "#usage" do
    it "returns the usage as a Usage for each interval" do
      stub_usage
      _(amber.usage(site_id: site_id, start_date: '2023-06-17', end_date: '2023-06-17').collect(&:kwh)).must_equal([0.82, -0.4])
    end

    it "passes start_date and end_date on" do
      stub = stub_usage(query: {'startDate' => '2023-06-11', 'endDate' => '2023-06-17'})
      amber.usage(site_id: site_id, start_date: Date.new(2023, 6, 11), end_date: Date.new(2023, 6, 17))
      assert_requested(stub)
    end
  end

  describe "#renewables" do
    it "returns the state's renewables as Renewables" do
      stub_renewables
      _(amber.renewables(state: 'vic').collect(&:descriptor)).must_equal(%w{ok notGreat worst})
    end

    it "passes nxt, previous, and resolution on" do
      stub = stub_renewables(query: {'next' => '2', 'previous' => '1', 'resolution' => '30'})
      amber.renewables(state: 'vic', nxt: 2, previous: 1, resolution: 30)
      assert_requested(stub)
    end
  end

  describe "#api_token" do
    it "is taken by a setter, and used by every request after" do
      stub_sites
      amber = Amber.new(api_token: 'an-old-token')
      amber.api_token = api_token
      _(amber.api_token).must_equal(api_token)
      _(amber.sites.size).must_equal(2)
    end

    it "is taken by a block yielding the Amber" do
      stub_sites
      amber = Amber.new{|a| a.api_token = api_token}
      _(amber.sites.size).must_equal(2)
    end

    it "is named as missing when a request is made without it" do
      error = _{Amber.new.sites}.must_raise(ArgumentError)
      _(error.message).must_equal('api_token is missing.')
    end
  end

  describe "AmberElectric" do
    it "is Amber, under its name before 0.2.0" do
      _(AmberElectric).must_be_same_as(Amber)
      _(AmberElectric::Site).must_be_same_as(Amber::Site)
    end
  end
end
