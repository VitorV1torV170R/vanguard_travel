class Airport < ApplicationRecord
	has_many :departure_flights, class_name: 'Flight', foreign_key: 'origin'
	has_many :arrival_flights, class_name: 'Flight', foreign_key: 'destination'
end
