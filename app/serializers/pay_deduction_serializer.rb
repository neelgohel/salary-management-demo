class PayDeductionSerializer < ApplicationSerializer
  attributes :id, :country_id, :name, :calculation_type, :value, :created_at, :updated_at
end
