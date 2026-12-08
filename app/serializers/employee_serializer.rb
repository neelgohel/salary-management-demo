class EmployeeSerializer < ApplicationSerializer
  attributes :id, :email, :employee_code, :first_name, :last_name, :personal_email,
             :country_id, :date_of_joining, :is_full_admin,
             :date_of_exit, :status, :mobile, :created_at, :updated_at

  belongs_to :country, serializer: CountrySerializer
  has_one :current_designation

  attribute :full_name do |object|
    "#{object.object.first_name} #{object.object.last_name}"
  end
end
