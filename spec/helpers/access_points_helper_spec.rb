require "rails_helper"

RSpec.describe AccessPointsHelper, type: :helper do
  it "dá o nome do restaurante junto com o campus" do
    restaurant = Restaurant.new(name: "RU Central", campus: "Darcy Ribeiro")
    expect(helper.restaurant_campus_label(restaurant)).to eq("RU Central - Darcy Ribeiro")
  end
end
