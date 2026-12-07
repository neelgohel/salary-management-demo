class Employee < ApplicationRecord
  STATUSES = { active: 0, terminated: 1 }.freeze
  enum :status, STATUSES

  belongs_to :country
  has_many :employee_designations, dependent: :destroy
  accepts_nested_attributes_for :employee_designations
  has_many :designations, through: :employee_designations
  has_one :current_employee_designation,
          -> { where(is_current: true) },
          class_name: "EmployeeDesignation"
  has_one :current_designation, through: :current_employee_designation, source: :designation
  has_many :payslips

  devise :invitable, :database_authenticatable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist

  validates :first_name, :last_name, :personal_email, :employee_code,
            :date_of_joining, :status, :mobile, presence: true
  validates :personal_email, format: { with: Devise.email_regexp }, uniqueness: true
  validates :mobile, uniqueness: true
  validates :employee_code, uniqueness: true
  validates :date_of_exit, comparison: { greater_than_or_equal_to: :date_of_joining }, allow_nil: true

  accepts_nested_attributes_for :employee_designations
end
