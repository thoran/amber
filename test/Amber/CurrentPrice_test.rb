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

    it "returns the interval's tariff information as a CurrentPrice::TariffInformation" do
      _(current_price.tariff_information).must_be_instance_of(Amber::CurrentPrice::TariffInformation)
      _(current_price.tariff_information.period).must_equal('peak')
      _(current_price.tariff_information.season).must_equal('winter')
      _(current_price.tariff_information.block).must_be_nil
      _(current_price.tariff_information.demand_window).must_equal(false)
    end

    it "returns the interval's range as a CurrentPrice::Range" do
      _(current_price.range).must_be_instance_of(Amber::CurrentPrice::Range)
      _(current_price.range.min).must_equal(10.5)
      _(current_price.range.max).must_equal(14.25)
    end

    it "returns the interval's advanced price as a CurrentPrice::AdvancedPrice" do
      _(current_price.advanced_price).must_be_instance_of(Amber::CurrentPrice::AdvancedPrice)
      _(current_price.advanced_price.low).must_equal(25.1)
      _(current_price.advanced_price.predicted).must_equal(31.47)
      _(current_price.advanced_price.high).must_equal(40.2)
    end

    it "gives nil for tariffInformation, range and advancedPrice where the API gives null" do
      current_prices = JSON.parse(fixture('current_prices'))
      current_prices.first.merge!('tariffInformation' => nil, 'range' => nil, 'advancedPrice' => nil)
      stub_prices_current(body: JSON.generate(current_prices))
      _(current_price.tariff_information).must_be_nil
      _(current_price.range).must_be_nil
      _(current_price.advanced_price).must_be_nil
    end

    it "gives nil for range and advancedPrice where the API gives none, as for an actual interval" do
      current_prices = JSON.parse(fixture('current_prices'))
      current_prices.first['type'] = 'ActualInterval'
      current_prices.first.delete('range')
      current_prices.first.delete('advancedPrice')
      stub_prices_current(body: JSON.generate(current_prices))
      _(current_price.range).must_be_nil
      _(current_price.advanced_price).must_be_nil
    end
  end

  describe Amber::CurrentPrice::TariffInformation do
    describe ".new_from_hash" do
      it "builds a TariffInformation from the API's hash for it" do
        tariff_information = Amber::CurrentPrice::TariffInformation.new_from_hash('period' => 'offPeak', 'block' => 1)
        _([tariff_information.period, tariff_information.season, tariff_information.block, tariff_information.demand_window]).must_equal(['offPeak', nil, 1, nil])
      end
    end
  end

  describe Amber::CurrentPrice::Range do
    describe ".new_from_hash" do
      it "builds a Range from the API's hash for it" do
        range = Amber::CurrentPrice::Range.new_from_hash('min' => 1.5, 'max' => 2.5)
        _([range.min, range.max]).must_equal([1.5, 2.5])
      end
    end
  end

  describe Amber::CurrentPrice::AdvancedPrice do
    describe ".new_from_hash" do
      it "builds an AdvancedPrice from the API's hash for it" do
        advanced_price = Amber::CurrentPrice::AdvancedPrice.new_from_hash('low' => 1, 'predicted' => 3, 'high' => 10)
        _([advanced_price.low, advanced_price.predicted, advanced_price.high]).must_equal([1, 3, 10])
      end
    end
  end
end
