# Amber/Price.rb
# Amber::Price

require 'date'

class Amber
  class Price
    class TariffInformation
      class << self
        def new_from_hash(tariff_information)
          self.new(
            period: tariff_information['period'],
            season: tariff_information['season'],
            block: tariff_information['block'],
            demand_window: tariff_information['demandWindow']
          )
        end
      end # class << self

      attr_reader\
        :period,
        :season,
        :block,
        :demand_window

      private

      def initialize(period:, season:, block:, demand_window:)
        @period = period
        @season = season
        @block = block
        @demand_window = demand_window
      end
    end

    class Range
      class << self
        def new_from_hash(range)
          self.new(
            min: range['min'],
            max: range['max']
          )
        end
      end # class << self

      attr_reader\
        :min,
        :max

      private

      def initialize(min:, max:)
        @min = min
        @max = max
      end
    end

    class AdvancedPrice
      class << self
        def new_from_hash(advanced_price)
          self.new(
            low: advanced_price['low'],
            predicted: advanced_price['predicted'],
            high: advanced_price['high']
          )
        end
      end # class << self

      attr_reader\
        :low,
        :predicted,
        :high

      private

      def initialize(low:, predicted:, high:)
        @low = low
        @predicted = predicted
        @high = high
      end
    end

    class << self
      def all(client: nil, api_token: nil, site_id:, start_date: nil, end_date: nil, resolution: nil)
        load(client: client, api_token: api_token, site_id: site_id, start_date: start_date, end_date: end_date, resolution: resolution)
      end

      def new_from_hash(price)
        self.new(
          type: price['type'],
          date: price['date'],
          duration: price['duration'],
          start_time: price['startTime'],
          end_time: price['endTime'],
          nem_time: price['nemTime'],
          per_kwh: price['perKwh'],
          renewables: price['renewables'],
          spot_per_kwh: price['spotPerKwh'],
          channel_type: price['channelType'],
          tariff_information: price['tariffInformation'] && TariffInformation.new_from_hash(price['tariffInformation']),
          spike_status: price['spikeStatus'],
          descriptor: price['descriptor'],
          estimate: price['estimate'],
          range: price['range'] && Range.new_from_hash(price['range']),
          advanced_price: price['advancedPrice'] && AdvancedPrice.new_from_hash(price['advancedPrice'])
        )
      end

      private

      def load(client: nil, api_token: nil, site_id:, start_date:, end_date:, resolution:)
        client ||= Client.new(api_token: api_token)
        client.prices(site_id: site_id, start_date: start_date, end_date: end_date, resolution: resolution).collect{|price| new_from_hash(price)}
      end
    end # class << self

    attr_reader\
      :type,
      :date,
      :duration,
      :start_time,
      :end_time,
      :nem_time,
      :per_kwh,
      :renewables,
      :spot_per_kwh,
      :channel_type,
      :tariff_information,
      :spike_status,
      :descriptor,
      :estimate,
      :range,
      :advanced_price

    private

    def initialize(type:, date:, duration:, start_time:, end_time:, nem_time:, per_kwh:, renewables:, spot_per_kwh:, channel_type:, tariff_information:, spike_status:, descriptor:, estimate:, range:, advanced_price:)
      @type = type
      @date = Date.parse(date)
      @duration = duration
      @start_time = DateTime.parse(start_time)
      @end_time = DateTime.parse(end_time)
      @nem_time = DateTime.parse(nem_time)
      @per_kwh = per_kwh
      @renewables = renewables
      @spot_per_kwh = spot_per_kwh
      @channel_type = channel_type
      @tariff_information = tariff_information
      @spike_status = spike_status
      @descriptor = descriptor
      @estimate = estimate
      @range = range
      @advanced_price = advanced_price
    end
  end
end
