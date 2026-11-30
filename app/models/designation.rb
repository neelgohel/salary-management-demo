class Designation < ApplicationRecord
  validates :title, presence: true, uniqueness: true
end
