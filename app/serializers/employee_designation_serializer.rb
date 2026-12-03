class EmployeeDesignationSerializer < ApplicationSerializer
  attributes :id, :employee_id, :designation_id, :from_date, :to_date, :ctc, :is_current, :created_at, :updated_at

  belongs_to :employee, serializer: EmployeeSerializer
  belongs_to :designation, serializer: DesignationSerializer


  attribute :currency do |object|
    object.object.employee.country.currency
  end
end
