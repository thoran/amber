# Amber.rb
# Amber

require_relative 'Amber/Client'
require_relative 'Amber/Site'
require_relative 'Amber/CurrentPrice'

class Amber
  def initialize(api_token:)
    @api_token = api_token
  end

  def sites
    Amber::Site.all(api_token: @api_token)
  end

  def prices_current(site_id:, nxt: nil, previous: nil, resolution: nil)
    Amber::CurrentPrice.all(api_token: @api_token, site_id: site_id, nxt: nxt, previous: previous, resolution: resolution)
  end
end

AmberElectric = Amber
