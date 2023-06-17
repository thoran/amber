# AmberElectric/CurrentPrice.rb
# AmberElectric::CurrentPrice

require 'date'

class AmberElectric
  class CurrentPrice
    @list = []

    class << self
      def all(client: nil, api_token:, site_id:, nxt: nil, previous: nil, resolution: nil)
        load(client: client, api_token: api_token, site_id: site_id, nxt: nxt, previous: previous, resolution: resolution)
      end

      private

      def load(client: nil, api_token:, site_id:, nxt: nil, previous: nil, resolution: nil)
        client ||= Client.new(api_token: api_token)
        client.prices_current(site_id: site_id, nxt: nxt, previous: previous, resolution: resolution).each do |current_price|
          @list << self.new(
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
            spike_status: current_price['spikeStatus'],
            descriptor: current_price['descriptor'],
            estimate: current_price['estimate']
          )
        end
        @list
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
      :spike_status,
      :descriptor,
      :estimate

    def initialize(type:, date:, duration:, start_time:, end_time:, nem_time:, per_kwh:, renewables:, spot_per_kwh:, channel_type:, spike_status:, descriptor:, estimate:)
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
      @spike_status = spike_status
      @descriptor = descriptor
      @estimate = estimate
    end
  end
end
