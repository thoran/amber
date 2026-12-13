# Amber/CurrentPrice.rb
# Amber::CurrentPrice

require 'date'

class Amber
  class CurrentPrice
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
      def all(client: nil, api_token: nil, site_id:, nxt: nil, previous: nil, resolution: nil)
        load(client: client, api_token: api_token, site_id: site_id, nxt: nxt, previous: previous, resolution: resolution)
      end

      private

      def load(client: nil, api_token: nil, site_id:, nxt:, previous:, resolution:)
        client ||= Client.new(api_token: api_token)
        client.prices_current(site_id: site_id, nxt: nxt, previous: previous, resolution: resolution).collect do |current_price|
          self.new(
            type: current_price['type'],
            date: current_price['date'],
            duration: current_price['duration'],
            start_time: current_price['startTime'],
            end_time: current_price['endTime'],
            nem_time: current_price['nemTime'],
            per_kwh: current_price['perKwh'],
            renewables: current_price['renewables'],
            spot_per_kwh: current_price['spotPerKwh'],
            channel_type: current_price['channelType'],
            tariff_information: current_price['tariffInformation'] && TariffInformation.new_from_hash(current_price['tariffInformation']),
            spike_status: current_price['spikeStatus'],
            descriptor: current_price['descriptor'],
            estimate: current_price['estimate'],
            range: current_price['range'] && Range.new_from_hash(current_price['range']),
            advanced_price: current_price['advancedPrice'] && AdvancedPrice.new_from_hash(current_price['advancedPrice'])
          )
        end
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
