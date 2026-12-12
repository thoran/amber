# test/Amber/CurrentPrice_test.rb

require_relative '../helper'

describe Amber::CurrentPrice do
  before do
    stub_prices_current
  end

  describe ".all" do
    let(:current_price){Amber::CurrentPrice.all(api_token: api_token, site_id: site_id).first}

    it "returns a CurrentPrice for each interval" do
      _(Amber::CurrentPrice.all(api_token: api_token, site_id: site_id).collect(&:class)).must_equal([Amber::CurrentPrice])
    end

    it "returns only the prices it loaded, however often it's called" do
      Amber::CurrentPrice.all(api_token: api_token, site_id: site_id)
      _(Amber::CurrentPrice.all(api_token: api_token, site_id: site_id).size).must_equal(1)
    end

    it "takes the interval's fields" do
      _(current_price.type).must_equal('CurrentInterval')
      _(current_price.duration).must_equal(30)
      _(current_price.per_kwh).must_equal(31.47)
      _(current_price.renewables).must_equal(24.5)
      _(current_price.spot_per_kwh).must_equal(12.06)
      _(current_price.channel_type).must_equal('general')
      _(current_price.spike_status).must_equal('none')
      _(current_price.descriptor).must_equal('neutral')
      _(current_price.estimate).must_equal(true)
    end

    it "uses the client given, rather than making one" do
      client = Amber::Client.new(api_token: api_token)
      _(Amber::CurrentPrice.all(client: client, site_id: site_id).first.per_kwh).must_equal(31.47)
    end

    it "parses date as a Date, and the times as DateTimes" do
      _(current_price.date).must_equal(Date.new(2023, 6, 17))
      _(current_price.start_time).must_equal(DateTime.parse('2023-06-17T09:30:01Z'))
      _(current_price.end_time).must_equal(DateTime.parse('2023-06-17T10:00:00Z'))
      _(current_price.nem_time).must_equal(DateTime.parse('2023-06-17T20:00:00+10:00'))
    end
  end
end
