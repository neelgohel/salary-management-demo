class Designation < ApplicationRecord
  belongs_to :department
  
  validates :title, presence: true, uniqueness: true
end
