# amber.rb

## Description

A Ruby API client for Amber (amber.com.au), the electricity retailer: a customer's sites, with their channels, the prices at a site, current or over a range of dates, its usage over a range of dates, and the renewables in a state's grid, each as an object.


## Installation

Add this line to your application's Gemfile:

```ruby
  gem 'amber.rb'
```

And then execute:

```bash
  $ bundle
```

Or install it yourself as:

```bash
  $ gem install amber.rb
```


## Usage

### Setup

An API token is made on Amber's developer page, https://app.amber.com.au/developers.

There's three ways to do setup...

1. Supply an API token upon instantiation:

```ruby
  require 'amber'

  amber = Amber.new(api_token: api_token)
```

2. Or via the setter:

```ruby
  amber = Amber.new
  amber.api_token = api_token
```

3. Or with a block:

```ruby
  amber = Amber.new do |a|
    a.api_token = api_token
  end
```

A request made without one raises `ArgumentError`, `api_token is missing.`


### Sites

```ruby
  sites = amber.sites
  site = sites.first
  site.id               # => "01J..."
  site.nmi              # => "..."
  site.network          # => "Jemena"
  site.status           # => "active"
  site.active_from      # => #<Date: 2023-01-01>
  site.closed_on        # => nil
  site.interval_length  # => 30
  site.channels.collect(&:identifier)  # => ["E1", "B1"]
```

A site's `active_from` is nil where Amber gives no date for it, and its `closed_on` is nil until it closes. `interval_length` is the length in minutes of the intervals it's billed on, 5 or 30.


### Prices

The prices at a site for each interval over a range of dates, of at most seven days, past, current, and forecast:

```ruby
  prices = amber.prices(site_id: site.id, start_date: Date.new(2023, 6, 11), end_date: Date.new(2023, 6, 17))
  price = prices.first
  price.type        # => "ActualInterval"
  price.date        # => #<Date: 2023-06-11>
  price.per_kwh     # => 29.83
  price.descriptor  # => "neutral"
```

`start_date:` and `end_date:` are sent as `startDate` and `endDate`, and may be Dates or strings such as `"2023-06-11"`; each defaults to today. The length of the intervals in minutes, 5 or 30, is asked for with `resolution:`, the default being the site's `interval_length`.

A `Price` has the same fields as a current price, below. Its `type` is `ActualInterval`, `CurrentInterval`, or `ForecastInterval`, and `estimate` is nil on any but the current interval.


### Current prices

```ruby
  current_prices = amber.prices_current(site_id: site.id)
  current_price = current_prices.first
  current_price.per_kwh       # => 31.47
  current_price.spot_per_kwh  # => 12.06
  current_price.renewables    # => 24.5
  current_price.descriptor    # => "neutral"
  current_price.start_time    # => #<DateTime: 2023-06-17T09:30:01+00:00>
  current_price.tariff_information.period  # => "peak"
  current_price.range.max                  # => 14.25
  current_price.advanced_price.predicted   # => 31.47
```

A `CurrentPrice` is a `Price`, asked for by where it falls from now rather than by date.

`tariff_information` is a `Price::TariffInformation`, with `period`, `season`, `block`, and `demand_window`, each nil where it doesn't apply to the site's tariff. `range`, a `Price::Range` with `min` and `max`, and `advanced_price`, a `Price::AdvancedPrice` with `low`, `predicted`, and `high`, come only on current and forecast intervals. Each of the three is nil where Amber gives none. Each class is named under `CurrentPrice` too, as `CurrentPrice::Range`, as it was before 0.7.0.

The intervals either side of the current one are asked for with `nxt:` (sent as `next`) and `previous:`, and their length in minutes with `resolution:`:

```ruby
  amber.prices_current(site_id: site.id, nxt: 2, previous: 1, resolution: 30)
```


### Usage at a site

What was used and fed in at a site, on each of its channels, for each interval over a range of dates, of at most seven days:

```ruby
  usage = amber.usage(site_id: site.id, start_date: Date.new(2023, 6, 11), end_date: Date.new(2023, 6, 17))
  interval = usage.first
  interval.channel_identifier  # => "E1"
  interval.kwh                 # => 0.82
  interval.cost                # => 24.46
  interval.quality             # => "billable"
  interval.per_kwh             # => 29.83
```

`start_date:` and `end_date:` are required, and are sent as `startDate` and `endDate`, as Dates or strings. `kwh` is negative for what was fed in, and `quality` is `estimated` where the meter couldn't be read, or `billable`. A `Usage` has a price's fields too, but for `estimate`, `range`, and `advanced_price`.


### Renewables

The percentage of renewables in a state's grid, for the current interval, the past ones, and those forecast, in `nsw`, `sa`, `qld`, or `vic`:

```ruby
  renewables = amber.renewables(state: 'vic')
  renewable = renewables.first
  renewable.type        # => "CurrentRenewable"
  renewable.renewables  # => 38.6
  renewable.descriptor  # => "notGreat"
  renewable.start_time  # => #<DateTime: 2023-06-17T09:30:01+00:00>
```

`descriptor` is `best`, `great`, `ok`, `notGreat`, or `worst`, and `type` is `ActualRenewable`, `CurrentRenewable`, or `ForecastRenewable`. The intervals either side of the current one are asked for with `nxt:` (sent as `next`) and `previous:`, and their length in minutes, 5 or 30, with `resolution:`, the default being 30:

```ruby
  amber.renewables(state: 'vic', nxt: 2, previous: 1, resolution: 30)
```


### The client

`Amber::Client` returns the parsed JSON instead:

```ruby
  client = Amber::Client.new(api_token: api_token)
  client.sites
  client.prices(site_id: site.id, start_date: '2023-06-11', end_date: '2023-06-17')
  client.prices_current(site_id: site.id)
  client.usage(site_id: site.id, start_date: '2023-06-11', end_date: '2023-06-17')
  client.renewables(state: 'vic')
```

It takes its token in the same three ways as Amber does. `Amber::Site.all`, `Amber::Price.all`, `Amber::CurrentPrice.all`, `Amber::Usage.all`, and `Amber::Renewable.all` take either a client, as `client:`, or a token, as `api_token:`.


### Errors

A request which fails raises `Amber::Error`, carrying the status as `code` and the response's `body`, with the status's reason phrase as the message:

```ruby
  begin
    amber.sites
  rescue Amber::Error => e
    e.code     # => "401"
    e.message  # => "Unauthorized"
  end
```


### Logging

A client logs when it has somewhere to log to, and not at all when it does not. Hand it any object answering to `#info` and `#error`; the standard library's `Logger` will do.

```ruby
  require 'logger'

  client = Amber::Client.new(api_token: api_token, logger: Logger.new($stdout))
  sites = Amber::Site.all(client: client)
```

A request is logged with its args and without its headers, the only one being the token. A response is logged as info where it succeeded, and as an error where it did not.

Amber takes no logger, being a convenience over the client: to log, pass a client to `Amber::Site.all`, `Amber::Price.all`, `Amber::CurrentPrice.all`, `Amber::Usage.all`, or `Amber::Renewable.all`.


### AmberElectric

Before 0.2.0 the class was AmberElectric, which remains as an alias of Amber.


## Testing

```bash
  $ rake
```

The tests stub the API with fixtures written by hand, so no token is needed.


## License

MIT License. See LICENSE file for details.


## Contributing

1. Fork it: https://github.com/thoran/amber/fork
2. Create your feature branch: `git checkout -b my-new-feature`
3. Commit your changes: `git commit -am 'Add some feature'`
4. Push to the branch: `git push origin my-new-feature`
5. Create a new pull request
