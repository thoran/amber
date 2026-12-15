# Amber/Usage.rb
# Amber::Usage

require 'date'

require_relative './Price'

class Amber
  class Usage
    class << self
      def all(client: nil, api_token: nil, site_id:, start_date:, end_date:)
        load(client: client, api_token: api_token, site_id: site_id, start_date: start_date, end_date: end_date)
      end

      def new_from_hash(usage)
        self.new(
          type: usage['type'],
          date: usage['date'],
          duration: usage['duration'],
          start_time: usage['startTime'],
          end_time: usage['endTime'],
          nem_time: usage['nemTime'],
          per_kwh: usage['perKwh'],
          renewables: usage['renewables'],
          spot_per_kwh: usage['spotPerKwh'],
          channel_type: usage['channelType'],
          tariff_information: usage['tariffInformation'] && Price::TariffInformation.new_from_hash(usage['tariffInformation']),
          spike_status: usage['spikeStatus'],
          descriptor: usage['descriptor'],
          channel_identifier: usage['channelIdentifier'],
          kwh: usage['kwh'],
          quality: usage['quality'],
          cost: usage['cost']
        )
      end

      private

      def load(client: nil, api_token: nil, site_id:, start_date:, end_date:)
        client ||= Client.new(api_token: api_token)
        client.usage(site_id: site_id, start_date: start_date, end_date: end_date).collect{|usage| new_from_hash(usage)}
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
      :channel_identifier,
      :kwh,
      :quality,
      :cost

    private

    def initialize(type:, date:, duration:, start_time:, end_time:, nem_time:, per_kwh:, renewables:, spot_per_kwh:, channel_type:, tariff_information:, spike_status:, descriptor:, channel_identifier:, kwh:, quality:, cost:)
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
      @channel_identifier = channel_identifier
      @kwh = kwh
      @quality = quality
      @cost = cost
    end
  end
end
