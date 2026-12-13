# test/Amber/Site_test.rb

require_relative '../helper'

describe Amber::Site do
  before do
    stub_sites
  end

  describe ".all" do
    let(:site){Amber::Site.all(api_token: api_token).first}

    it "returns a Site for each site" do
      _(Amber::Site.all(api_token: api_token).collect(&:class)).must_equal([Amber::Site, Amber::Site])
    end

    it "returns only the sites it loaded, however often it's called" do
      Amber::Site.all(api_token: api_token)
      _(Amber::Site.all(api_token: api_token).collect(&:id)).must_equal([site_id, '01J000000000000000000SITE2'])
    end

    it "gives each site only its own channels" do
      sites = Amber::Site.all(api_token: api_token)
      _(sites.collect{|site| site.channels.collect(&:tariff)}).must_equal([%w{A100 A100}, %w{GD1}])
    end

    it "takes the site's fields" do
      _(site.id).must_equal(site_id)
      _(site.nmi).must_equal('0000000000')
      _(site.network).must_equal('Jemena')
      _(site.status).must_equal('active')
    end

    it "parses activeFrom as a Date" do
      _(site.active_from).must_equal(Date.new(2023, 1, 1))
    end

    it "gives nil for activeFrom where the API gives none" do
      sites = JSON.parse(fixture('sites'))
      sites.first.delete('activeFrom')
      stub_sites(body: JSON.generate(sites))
      _(site.active_from).must_be_nil
    end

    it "parses closedOn as a Date" do
      _(Amber::Site.all(api_token: api_token).last.closed_on).must_equal(Date.new(2024, 3, 31))
    end

    it "gives nil for closedOn where the API gives none" do
      _(site.closed_on).must_be_nil
    end

    it "takes the site's interval length in minutes" do
      _(Amber::Site.all(api_token: api_token).collect(&:interval_length)).must_equal([30, 5])
    end

    it "returns the site's channels as Site::Channels" do
      _(site.channels.collect(&:identifier)).must_equal(%w{E1 B1})
      _(site.channels.collect(&:type)).must_equal(%w{general feedIn})
      _(site.channels.collect(&:tariff)).must_equal(%w{A100 A100})
    end

    it "uses the client given, rather than making one" do
      client = Amber::Client.new(api_token: api_token)
      _(Amber::Site.all(client: client).first.id).must_equal(site_id)
    end
  end

  describe Amber::Site::Channel do
    describe ".new_from_hash" do
      it "builds a Channel from the API's hash for it" do
        channel = Amber::Site::Channel.new_from_hash('identifier' => 'E1', 'type' => 'general', 'tariff' => 'A100')
        _([channel.identifier, channel.type, channel.tariff]).must_equal(%w{E1 general A100})
      end
    end
  end
end
