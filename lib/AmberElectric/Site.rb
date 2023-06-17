# AmberElectric/Site.rb
# AmberElectric::Site

require 'date'

class AmberElectric
  class Site

    class Channel
      @list = []

      class << self
        def load(channels)
          channels.each do |channel|
            @list << self.new(
              identifier: channel['identifier'],
              type: channel['type'],
              tariff: channel['tariff']
            )
          end
          @list
        end
      end # class << self

      attr_reader\
        :identifier,
        :type,
        :tariff

      def initialize(identifier:, type:, tariff:)
        @identifier = identifier
        @type = type
        @tariff = tariff
      end
    end

    @list = []

    class << self
      def all(client: nil, api_token:)
        load(client: client, api_token: api_token)
      end

      private
    
      def load(client: nil, api_token:)
        client ||= Client.new(api_token: api_token)
        client.sites.each do |site|
          @list << self.new(
            id: site['id'],
            nmi: site['nmi'],
            channels: Channel.load(site['channels']),
            network: site['network'],
            status: site['status'],
            active_from: site['activeFrom']
          )
        end
        @list
      end
    end # class << self

    attr_reader\
      :id,
      :nmi,
      :channels,
      :network,
      :status,
      :active_from

    def initialize(id:, nmi:, channels:, network:, status:, active_from:)
      @id = id
      @nmi = nmi
      @channels = channels
      @network = network
      @status = status
      @active_from = Date.parse(active_from)
    end
  end
end
