# test/Amber/Renewable_test.rb

require_relative '../helper'

describe Amber::Renewable do
  before do
    stub_renewables
  end

  describe ".all" do
    let(:renewables){Amber::Renewable.all(api_token: api_token, state: 'vic')}
    let(:current_renewable){renewables[1]}

    it "returns a Renewable for each interval" do
      _(renewables.collect(&:class)).must_equal([Amber::Renewable, Amber::Renewable, Amber::Renewable])
    end

    it "returns actual, current, and forecast intervals alike" do
      _(renewables.collect(&:type)).must_equal(%w{ActualRenewable CurrentRenewable ForecastRenewable})
    end

    it "takes the interval's fields" do
      _(current_renewable.duration).must_equal(30)
      _(current_renewable.renewables).must_equal(38.6)
      _(current_renewable.descriptor).must_equal('notGreat')
    end

    it "uses the client given, rather than making one" do
      client = Amber::Client.new(api_token: api_token)
      _(Amber::Renewable.all(client: client, state: 'vic').first.renewables).must_equal(41.2)
    end

    it "asks for the state given" do
      stub = stub_renewables(state: 'sa')
      Amber::Renewable.all(api_token: api_token, state: 'sa')
      assert_requested(stub)
    end

    it "passes nxt as next, and previous and resolution as they are" do
      stub = stub_renewables(query: {'next' => '2', 'previous' => '1', 'resolution' => '5'})
      Amber::Renewable.all(api_token: api_token, state: 'vic', nxt: 2, previous: 1, resolution: 5)
      assert_requested(stub)
    end

    it "parses date as a Date, and the times as DateTimes" do
      _(current_renewable.date).must_equal(Date.new(2023, 6, 17))
      _(current_renewable.start_time).must_equal(DateTime.parse('2023-06-17T09:30:01Z'))
      _(current_renewable.end_time).must_equal(DateTime.parse('2023-06-17T10:00:00Z'))
      _(current_renewable.nem_time).must_equal(DateTime.parse('2023-06-17T20:00:00+10:00'))
    end
  end

  describe ".new_from_hash" do
    it "builds a Renewable from one interval's hash" do
      renewable = Amber::Renewable.new_from_hash(JSON.parse(fixture('renewables')).first)
      _(renewable).must_be_instance_of(Amber::Renewable)
      _(renewable.renewables).must_equal(41.2)
    end
  end
end
