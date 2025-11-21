class CreateBookingPaxes < ActiveRecord::Migration[8.0]
  def change
    create_table :booking_paxes do |t|
      t.string :name
      t.string :cpf
      t.string :email
      t.string :phone
      t.string :notification_pref
      t.bigint :agency_id
      t.bigint :bookings_id

      t.timestamps
    end
  end
end
