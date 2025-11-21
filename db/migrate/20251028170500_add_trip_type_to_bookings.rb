class AddTripTypeToBookings < ActiveRecord::Migration[7.0]
  def change
    # Make this migration idempotent: only add the column if it doesn't already exist.
    unless column_exists?(:bookings, :trip_type)
      add_column :bookings, :trip_type, :string, null: false, default: 'one_way'
    end
  end
end
