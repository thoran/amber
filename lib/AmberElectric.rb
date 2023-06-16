# AmberElectric.rb
# AmberElectric

# 20230615, 16
# 0.0.0

require_relative 'AmberElectric/Client'

class AmberElectric
  def initialize(api_token:)
    @api_token = api_token
  end

  def sites
    AmberElectric::Client.new(api_token: @api_token).sites
  end

  def prices_current(site_id:, nxt: nil, previous: nil, resolution: nil)
    AmberElectric::Client.new(api_token: @api_token).prices_current(site_id: site_id, nxt: nxt, previous: previous, resolution: resolution)
  end
end
