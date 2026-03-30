class Seat < ApplicationRecord
    belongs_to :car
    has_many :reservation_seats
end

