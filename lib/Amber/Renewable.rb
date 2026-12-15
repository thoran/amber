# Amber/Renewable.rb
# Amber::Renewable

require 'date'

class Amber
  class Renewable
    class << self
      def all(client: nil, api_token: nil, state:, nxt: nil, previous: nil, resolution: nil)
        load(client: client, api_token: api_token, state: state, nxt: nxt, previous: previous, resolution: resolution)
      end

      def new_from_hash(renewable)
        self.new(
          type: renewable['type'],
          date: renewable['date'],
          duration: renewable['duration'],
          start_time: renewable['startTime'],
          end_time: renewable['endTime'],
          nem_time: renewable['nemTime'],
          renewables: renewable['renewables'],
          descriptor: renewable['descriptor']
        )
      end

      private

      def load(client: nil, api_token: nil, state:, nxt:, previous:, resolution:)
        client ||= Client.new(api_token: api_token)
        client.renewables(state: state, nxt: nxt, previous: previous, resolution: resolution).collect{|renewable| new_from_hash(renewable)}
      end
    end # class << self

    attr_reader\
      :type,
      :date,
      :duration,
      :start_time,
      :end_time,
      :nem_time,
      :renewables,
      :descriptor

    private

    def initialize(type:, date:, duration:, start_time:, end_time:, nem_time:, renewables:, descriptor:)
      @type = type
      @date = Date.parse(date)
      @duration = duration
      @start_time = DateTime.parse(start_time)
      @end_time = DateTime.parse(end_time)
      @nem_time = DateTime.parse(nem_time)
      @renewables = renewables
      @descriptor = descriptor
    end
  end
end
