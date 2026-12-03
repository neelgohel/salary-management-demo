class CountrySerializer < ApplicationSerializer
  attributes %i[id name currency created_at updated_at].freeze
end
