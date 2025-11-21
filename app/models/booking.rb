class Booking < ApplicationRecord
	# A booking can have many booking_paxes (associação de passageiros ligados à reserva)
	has_many :booking_paxes, dependent: :destroy
	has_many :paxes, through: :booking_paxes
	has_many :flights, dependent: :nullify
	belongs_to :agency, optional: true

	# Airport associations (added by migration AddAirportRefsToBookings)
	# origin_airport and destination_airport reference rows in airports table
	belongs_to :origin_airport, class_name: 'Airport', foreign_key: 'origin_airport_id', optional: true
	belongs_to :destination_airport, class_name: 'Airport', foreign_key: 'destination_airport_id', optional: true
	has_many :alerts

	TRIP_TYPES = %w[one_way return round_trip].freeze

	validates :trip_type, presence: true, inclusion: { in: TRIP_TYPES }

	# Convenience: prefer explicit city fields if present when showing in views
	def origin_city_or_associated
		origin_city.presence || origin_airport&.city
	end

	def destination_city_or_associated
		destination_city.presence || destination_airport&.city
	end

	# Return the primary pax for this booking.
	# Preference order:
	# 1) associated paxes through booking_paxes
	# 2) first booking_pax -> pax (older references)
	# 3) booking.pax_id (legacy column)
	def primary_pax
		p = paxes.first
		return p if p.present?
		p = booking_paxes.first&.pax
		return p if p.present?
		Pax.find_by(id: pax_id)
	end
end
