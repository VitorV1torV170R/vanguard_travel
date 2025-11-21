class AddOriginAndDestinationTimeToBookings < ActiveRecord::Migration[7.0]
  def change
    add_column :bookings, :origin_time, :datetime
    add_column :bookings, :destination_time, :datetime
  end
end
