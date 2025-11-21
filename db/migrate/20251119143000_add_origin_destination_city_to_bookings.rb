class AddOriginDestinationCityToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :origin_city, :string
    add_column :bookings, :destination_city, :string
    add_index :bookings, :origin_city
    add_index :bookings, :destination_city
  end
end
