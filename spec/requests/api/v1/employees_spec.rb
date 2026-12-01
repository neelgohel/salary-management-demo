require 'rails_helper'

RSpec.describe "Api::V1::Employees", type: :request do
  let!(:auth_employee) { create(:employee) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "GET /api/v1/employees" do
    it "returns serialized employees without authentication secrets" do
      employee = create(:employee)

      get "/api/v1/employees", headers: auth_headers

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body).fetch("data")
      expect(data.pluck("id")).to match_array([ auth_employee.id, employee.id ])
      expect(data.first.keys).not_to include("encrypted_password", "reset_password_token", "unlock_token")
    end
  end
end
