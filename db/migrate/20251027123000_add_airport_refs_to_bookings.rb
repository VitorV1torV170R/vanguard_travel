class AddAirportRefsToBookings < ActiveRecord::Migration[7.0]
  def change
    add_reference :bookings, :origin_airport, foreign_key: { to_table: :airports }, index: true
    add_reference :bookings, :destination_airport, foreign_key: { to_table: :airports }, index: true
  end
end
