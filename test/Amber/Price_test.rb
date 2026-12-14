# test/Amber/Price_test.rb

require_relative '../helper'

describe Amber::Price do
  before do
    stub_prices
  end

  describe ".all" do
    let(:prices){Amber::Price.all(api_token: api_token, site_id: site_id)}
    let(:actual_price){prices[0]}
    let(:current_price){prices[1]}
    let(:forecast_price){prices[2]}

    it "returns a Price for each interval" do
      _(prices.collect(&:class)).must_equal([Amber::Price, Amber::Price, Amber::Price])
    end

    it "returns actual, current and forecast intervals alike" do
      _(prices.collect(&:type)).must_equal(%w{ActualInterval CurrentInterval ForecastInterval})
    end

    it "takes the interval's fields" do
      _(forecast_price.duration).must_equal(30)
      _(forecast_price.per_kwh).must_equal(33.02)
      _(forecast_price.renewables).must_equal(25.8)
      _(forecast_price.spot_per_kwh).must_equal(13.4)
      _(forecast_price.channel_type).must_equal('general')
      _(forecast_price.spike_status).must_equal('potential')
      _(forecast_price.descriptor).must_equal('high')
    end

    it "uses the client given, rather than making one" do
      client = Amber::Client.new(api_token: api_token)
      _(Amber::Price.all(client: client, site_id: site_id).first.per_kwh).must_equal(29.83)
    end

    it "passes start_date as startDate, end_date as endDate, and resolution as it is" do
      stub = stub_prices(query: {'startDate' => '2023-06-11', 'endDate' => '2023-06-17', 'resolution' => '30'})
      Amber::Price.all(api_token: api_token, site_id: site_id, start_date: Date.new(2023, 6, 11), end_date: '2023-06-17', resolution: 30)
      assert_requested(stub)
    end

    it "parses date as a Date, and the times as DateTimes" do
      _(actual_price.date).must_equal(Date.new(2023, 6, 17))
      _(actual_price.start_time).must_equal(DateTime.parse('2023-06-17T09:00:01Z'))
      _(actual_price.end_time).must_equal(DateTime.parse('2023-06-17T09:30:00Z'))
      _(actual_price.nem_time).must_equal(DateTime.parse('2023-06-17T19:30:00+10:00'))
    end

    it "returns the interval's tariff information as a Price::TariffInformation" do
      _(actual_price.tariff_information).must_be_instance_of(Amber::Price::TariffInformation)
      _(actual_price.tariff_information.period).must_equal('peak')
    end

    it "returns a forecast interval's range and advanced price" do
      _(forecast_price.range).must_be_instance_of(Amber::Price::Range)
      _([forecast_price.range.min, forecast_price.range.max]).must_equal([11.9, 16.3])
      _(forecast_price.advanced_price).must_be_instance_of(Amber::Price::AdvancedPrice)
      _(forecast_price.advanced_price.predicted).must_equal(33.02)
    end

    it "gives nil for range, advancedPrice and estimate on an actual interval, where the API gives none" do
      _(actual_price.range).must_be_nil
      _(actual_price.advanced_price).must_be_nil
      _(actual_price.estimate).must_be_nil
    end

    it "takes estimate on a current interval" do
      _(current_price.estimate).must_equal(true)
    end
  end

  describe ".new_from_hash" do
    it "builds a Price from one interval's hash" do
      price = Amber::Price.new_from_hash(JSON.parse(fixture('prices')).first)
      _(price).must_be_instance_of(Amber::Price)
      _(price.per_kwh).must_equal(29.83)
    end
  end

  describe Amber::Price::TariffInformation do
    describe ".new_from_hash" do
      it "builds a TariffInformation from the API's hash for it" do
        tariff_information = Amber::Price::TariffInformation.new_from_hash('period' => 'offPeak', 'block' => 1)
        _([tariff_information.period, tariff_information.season, tariff_information.block, tariff_information.demand_window]).must_equal(['offPeak', nil, 1, nil])
      end
    end
  end

  describe Amber::Price::Range do
    describe ".new_from_hash" do
      it "builds a Range from the API's hash for it" do
        range = Amber::Price::Range.new_from_hash('min' => 1.5, 'max' => 2.5)
        _([range.min, range.max]).must_equal([1.5, 2.5])
      end
    end
  end

  describe Amber::Price::AdvancedPrice do
    describe ".new_from_hash" do
      it "builds an AdvancedPrice from the API's hash for it" do
        advanced_price = Amber::Price::AdvancedPrice.new_from_hash('low' => 1, 'predicted' => 3, 'high' => 10)
        _([advanced_price.low, advanced_price.predicted, advanced_price.high]).must_equal([1, 3, 10])
      end
    end
  end
end
