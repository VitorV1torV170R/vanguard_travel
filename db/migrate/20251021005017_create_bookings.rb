class CreateBookings < ActiveRecord::Migration[8.0]
  def change
    create_table :bookings do |t|
      t.string :pnr
      t.datetime :booking_date
      t.string :status
      t.string :airline
      t.integer :total_passengers
      t.text :notes
      t.bigint :book_pax_id
      t.bigint :agency_id

      t.timestamps
    end
  end
end
