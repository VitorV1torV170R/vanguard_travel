class Flight < ApplicationRecord
	# now linked to Booking (flight belongs to a booking)
	belongs_to :booking, optional: true
	belongs_to :origin_airport, class_name: 'Airport', foreign_key: 'origin', optional: true
	belongs_to :destination_airport, class_name: 'Airport', foreign_key: 'destination', optional: true
end
