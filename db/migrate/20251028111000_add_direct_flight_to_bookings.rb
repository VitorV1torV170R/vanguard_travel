class AddDirectFlightToBookings < ActiveRecord::Migration[7.0]
  def change
    add_column :bookings, :direct_flight, :boolean, default: true, null: false
  end
end
