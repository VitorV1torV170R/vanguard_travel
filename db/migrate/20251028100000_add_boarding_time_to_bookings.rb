class AddBoardingTimeToBookings < ActiveRecord::Migration[7.0]
  def change
    add_column :bookings, :boarding_time, :datetime
  end
end
