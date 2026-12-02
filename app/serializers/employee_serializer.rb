class EmployeeSerializer < ApplicationSerializer
  attributes :id, :email, :employee_code, :first_name, :last_name, :personal_email,
             :department_id, :country_id, :current_designation_id, :date_of_joining,
             :date_of_exit, :status, :mobile, :created_at, :updated_at

  belongs_to :department, serializer: DepartmentSerializer
  belongs_to :country, serializer: CountrySerializer
  belongs_to :current_designation, serializer: DesignationSerializer

  attribute :full_name do |object|
    "#{object.object.first_name} #{object.object.last_name}"
  end
end
