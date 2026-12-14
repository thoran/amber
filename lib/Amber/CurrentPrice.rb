# Amber/CurrentPrice.rb
# Amber::CurrentPrice

require_relative './Price'

class Amber
  class CurrentPrice < Price
    class << self
      def all(client: nil, api_token: nil, site_id:, nxt: nil, previous: nil, resolution: nil)
        load(client: client, api_token: api_token, site_id: site_id, nxt: nxt, previous: previous, resolution: resolution)
      end

      private

      def load(client: nil, api_token: nil, site_id:, nxt:, previous:, resolution:)
        client ||= Client.new(api_token: api_token)
        client.prices_current(site_id: site_id, nxt: nxt, previous: previous, resolution: resolution).collect{|current_price| new_from_hash(current_price)}
      end
    end # class << self
  end
end
