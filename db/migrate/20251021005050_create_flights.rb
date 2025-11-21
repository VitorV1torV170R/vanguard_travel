class CreateFlights < ActiveRecord::Migration[8.0]
  def change
    create_table :flights do |t|
      t.string :flight_number
      t.string :origin
      t.string :destination
      t.datetime :departure_time
      t.datetime :arrival_time
      t.string :airline
      t.string :seat_number
      t.string :baggage_allowance
      t.bigint :book_pax_id

      t.timestamps
    end
  end
end
