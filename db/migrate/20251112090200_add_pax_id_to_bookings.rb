class AddPaxIdToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :pax_id, :bigint unless column_exists?(:bookings, :pax_id)

    reversible do |dir|
      dir.up do
        # Populate pax_id from booking_paxes (if any) choosing the first linked pax per booking
        execute <<-SQL.squish
          UPDATE bookings SET pax_id = sub.pax_id FROM (
            SELECT booking_id, pax_id FROM booking_paxes GROUP BY booking_id, pax_id
          ) AS sub WHERE bookings.id = sub.booking_id
        SQL
      end
    end
  end
end
