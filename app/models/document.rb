class Document < ApplicationRecord
	# Documents are now attached to Pax
	belongs_to :pax, optional: true
	has_one_attached :file
end
