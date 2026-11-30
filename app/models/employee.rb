class Employee < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable

  validates :first_name, :last_name, :personal_email, :employee_code,
            :date_of_joining, :status, :mobile, presence: true
  validates :personal_email, format: { with: Devise.email_regexp }, uniqueness: true
  validates :mobile, uniqueness: true
end
