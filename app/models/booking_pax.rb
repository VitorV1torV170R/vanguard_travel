class BookingPax < ApplicationRecord
		belongs_to :agency, optional: true
		belongs_to :booking, optional: true
		# now booking_pax references a pax (paxes table) via pax_id
		belongs_to :pax, class_name: 'Pax', optional: true
		# expose related records through the new relationships
		# flights belong to Booking; expose them via the linked booking
		has_many :flights, through: :booking
		# documents are attached to Pax (documents.pax_id); map them here by matching booking_paxes.pax_id -> documents.pax_id
		has_many :documents, primary_key: 'pax_id', foreign_key: 'pax_id', dependent: :destroy

  # Passenger-specific attributes were moved into the Pax model during a schema
  # refactor. BookingPax now acts as a join/link table and should not validate
  # passenger fields that no longer exist on this table.
end
