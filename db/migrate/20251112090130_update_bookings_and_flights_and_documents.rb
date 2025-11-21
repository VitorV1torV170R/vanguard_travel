class UpdateBookingsAndFlightsAndDocuments < ActiveRecord::Migration[8.0]
  def change
    # Remove booking_pax_id from bookings if present
    if column_exists?(:bookings, :book_pax_id)
      remove_column :bookings, :book_pax_id
    end

    # Change flights.book_pax_id -> flights.booking_id
    if column_exists?(:flights, :book_pax_id)
      # add booking_id and copy values
      add_column :flights, :booking_id, :bigint unless column_exists?(:flights, :booking_id)
      reversible do |dir|
        dir.up do
          execute <<-SQL.squish
            UPDATE flights SET booking_id = (
              SELECT booking_id FROM booking_paxes WHERE booking_paxes.id = flights.book_pax_id LIMIT 1
            )
          SQL
        end
      end
      remove_column :flights, :book_pax_id
    else
      add_column :flights, :booking_id, :bigint unless column_exists?(:flights, :booking_id)
    end

    # documents.book_pax_id -> documents.pax_id
    if column_exists?(:documents, :book_pax_id)
      add_column :documents, :pax_id, :bigint unless column_exists?(:documents, :pax_id)
      reversible do |dir|
        dir.up do
          execute <<-SQL.squish
            UPDATE documents SET pax_id = (
              SELECT pax_id FROM booking_paxes WHERE booking_paxes.id = documents.book_pax_id LIMIT 1
            )
          SQL
        end
      end
      remove_column :documents, :book_pax_id
    else
      add_column :documents, :pax_id, :bigint unless column_exists?(:documents, :pax_id)
    end
  end
end
