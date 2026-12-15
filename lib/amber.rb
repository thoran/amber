# amber.rb
# Amber

require_relative 'Amber/Client'
require_relative 'Amber/Error'
require_relative 'Amber/Site'
require_relative 'Amber/Price'
require_relative 'Amber/CurrentPrice'
require_relative 'Amber/Usage'
require_relative 'Amber/Renewable'
require_relative 'Amber/VERSION'

class Amber
  attr_accessor :api_token

  def sites
    Amber::Site.all(api_token: @api_token)
  end

  def prices(site_id:, start_date: nil, end_date: nil, resolution: nil)
    Amber::Price.all(api_token: @api_token, site_id: site_id, start_date: start_date, end_date: end_date, resolution: resolution)
  end

  def prices_current(site_id:, nxt: nil, previous: nil, resolution: nil)
    Amber::CurrentPrice.all(api_token: @api_token, site_id: site_id, nxt: nxt, previous: previous, resolution: resolution)
  end

  def usage(site_id:, start_date:, end_date:)
    Amber::Usage.all(api_token: @api_token, site_id: site_id, start_date: start_date, end_date: end_date)
  end

  def renewables(state:, nxt: nil, previous: nil, resolution: nil)
    Amber::Renewable.all(api_token: @api_token, state: state, nxt: nxt, previous: previous, resolution: resolution)
  end

  private

  def initialize(api_token: nil)
    @api_token = api_token
    yield(self) if block_given?
  end
end

AmberElectric = Amber
