class Airline < ApplicationRecord
  has_many :bookings
  has_one_attached :logo if respond_to?(:has_one_attached)
end
