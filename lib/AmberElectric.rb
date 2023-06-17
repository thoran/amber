# AmberElectric.rb
# AmberElectric

# 20230617
# 0.1.0

require_relative 'AmberElectric/Client'
require_relative 'AmberElectric/Site'
require_relative 'AmberElectric/CurrentPrice'

class AmberElectric
  def initialize(api_token:)
    @api_token = api_token
  end

  def sites
    AmberElectric::Site.all(api_token: @api_token)
  end

  def prices_current(site_id:, nxt: nil, previous: nil, resolution: nil)
    AmberElectric::CurrentPrice.all(api_token: @api_token, site_id: site_id, nxt: nxt, previous: previous, resolution: resolution)
  end
end
