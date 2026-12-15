# test/Amber/Usage_test.rb

require_relative '../helper'

describe Amber::Usage do
  before do
    stub_usage
  end

  describe ".all" do
    let(:usage){Amber::Usage.all(api_token: api_token, site_id: site_id, start_date: '2023-06-17', end_date: '2023-06-17')}
    let(:consumption){usage[0]}
    let(:feed_in){usage[1]}

    it "returns a Usage for each interval on each channel" do
      _(usage.collect(&:class)).must_equal([Amber::Usage, Amber::Usage])
      _(usage.collect(&:channel_identifier)).must_equal(%w{E1 B1})
    end

    it "takes the interval's fields" do
      _(consumption.type).must_equal('Usage')
      _(consumption.duration).must_equal(30)
      _(consumption.per_kwh).must_equal(29.83)
      _(consumption.renewables).must_equal(22.1)
      _(consumption.spot_per_kwh).must_equal(10.72)
      _(consumption.channel_type).must_equal('general')
      _(consumption.spike_status).must_equal('none')
      _(consumption.descriptor).must_equal('neutral')
    end

    it "takes the usage's own fields" do
      _(consumption.kwh).must_equal(0.82)
      _(consumption.quality).must_equal('billable')
      _(consumption.cost).must_equal(24.46)
    end

    it "gives what was fed in as negative kWh" do
      _(feed_in.channel_type).must_equal('feedIn')
      _(feed_in.kwh).must_equal(-0.4)
      _(feed_in.quality).must_equal('estimated')
    end

    it "uses the client given, rather than making one" do
      client = Amber::Client.new(api_token: api_token)
      _(Amber::Usage.all(client: client, site_id: site_id, start_date: '2023-06-17', end_date: '2023-06-17').first.kwh).must_equal(0.82)
    end

    it "takes Dates as well as strings" do
      _(Amber::Usage.all(api_token: api_token, site_id: site_id, start_date: Date.new(2023, 6, 17), end_date: Date.new(2023, 6, 17)).size).must_equal(2)
    end

    it "parses date as a Date, and the times as DateTimes" do
      _(consumption.date).must_equal(Date.new(2023, 6, 17))
      _(consumption.start_time).must_equal(DateTime.parse('2023-06-17T09:00:01Z'))
      _(consumption.end_time).must_equal(DateTime.parse('2023-06-17T09:30:00Z'))
      _(consumption.nem_time).must_equal(DateTime.parse('2023-06-17T19:30:00+10:00'))
    end

    it "returns the interval's tariff information as a Price::TariffInformation" do
      _(consumption.tariff_information).must_be_instance_of(Amber::Price::TariffInformation)
      _(consumption.tariff_information.period).must_equal('peak')
    end

    it "gives nil for tariffInformation where the API gives null" do
      _(feed_in.tariff_information).must_be_nil
    end

    it "requires start_date and end_date" do
      error = _{Amber::Usage.all(api_token: api_token, site_id: site_id)}.must_raise(ArgumentError)
      _(error.message).must_match(/start_date, :?end_date/)
    end
  end

  describe ".new_from_hash" do
    it "builds a Usage from one interval's hash" do
      usage = Amber::Usage.new_from_hash(JSON.parse(fixture('usage')).first)
      _(usage).must_be_instance_of(Amber::Usage)
      _(usage.kwh).must_equal(0.82)
    end
  end
end
