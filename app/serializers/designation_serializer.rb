class DesignationSerializer < ApplicationSerializer
  attributes :id, :title, :department_id, :created_at, :updated_at

  belongs_to :department, serializer: DepartmentSerializer
end
