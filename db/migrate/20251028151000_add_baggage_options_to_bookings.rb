class AddBaggageOptionsToBookings < ActiveRecord::Migration[7.0]
  def change
    # Use PostgreSQL string array to allow multiple selections ([], ['small','large'], etc.)
    add_column :bookings, :baggage_options, :string, array: true, default: []
  end
end
