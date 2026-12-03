class PayslipSerializer < ApplicationSerializer
  attributes :id, :employee_id, :from_date, :to_date, :lop_days, :created_at, :updated_at
end
