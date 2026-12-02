class Employee < ApplicationRecord
  STATUSES = { active: 0, terminated: 1 }.freeze
  enum :status, STATUSES
  
  belongs_to :department
  belongs_to :current_designation, class_name: 'Designation'
  belongs_to :country
  has_many :employee_designations, dependent: :destroy
  has_many :employee_ctcs

  devise :invitable, :database_authenticatable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist

  validates :first_name, :last_name, :personal_email, :employee_code,
            :date_of_joining, :status, :mobile, presence: true
  validates :personal_email, format: { with: Devise.email_regexp }, uniqueness: true
  validates :mobile, uniqueness: true
  validates :employee_code, uniqueness: true
end
