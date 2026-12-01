class EmployeeDesignationSerializer < ApplicationSerializer
  attributes :id, :employee_id, :designation_id, :from_date, :to_date, :created_at, :updated_at

  belongs_to :employee, serializer: EmployeeSerializer
  belongs_to :designation, serializer: DesignationSerializer
end
