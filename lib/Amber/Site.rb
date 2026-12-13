# Amber/Site.rb
# Amber::Site

require 'date'

class Amber
  class Site
    class Channel
      class << self
        def load(channels)
          channels.collect do |channel|
            self.new(
              identifier: channel['identifier'],
              type: channel['type'],
              tariff: channel['tariff']
            )
          end
        end
      end # class << self

      attr_reader\
        :identifier,
        :type,
        :tariff

      private

      def initialize(identifier:, type:, tariff:)
        @identifier = identifier
        @type = type
        @tariff = tariff
      end
    end

    class << self
      def all(client: nil, api_token: nil)
        load(client: client, api_token: api_token)
      end

      private

      def load(client: nil, api_token: nil)
        client ||= Client.new(api_token: api_token)
        client.sites.collect do |site|
          self.new(
            id: site['id'],
            nmi: site['nmi'],
            channels: Channel.load(site['channels']),
            network: site['network'],
            status: site['status'],
            active_from: site['activeFrom']
          )
        end
      end
    end # class << self

    attr_reader\
      :id,
      :nmi,
      :channels,
      :network,
      :status,
      :active_from

    private

    def initialize(id:, nmi:, channels:, network:, status:, active_from:)
      @id = id
      @nmi = nmi
      @channels = channels
      @network = network
      @status = status
      @active_from = active_from && Date.parse(active_from)
    end
  end
end
