require 'rails_helper'

RSpec.describe "Api::V1::Passwords", type: :request do
  let(:employee) { create(:employee) }
  let(:reset_password_token) { Devise.token_generator.generate(Employee, :reset_password_token) }

  describe "GET /api/v1/employees/password/edit" do
    it "reports a valid resource for a known reset-password token" do
      employee.update_columns(
        reset_password_token: reset_password_token.last,
        reset_password_sent_at: Time.current
      )

      get "/api/v1/employees/password/edit",
          params: { reset_password_token: reset_password_token.first },
          headers: { "Accept" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq("valid_resource" => true)
    end

    it "reports an invalid resource for an unknown reset-password token" do
      get "/api/v1/employees/password/edit",
          params: { reset_password_token: "invalid-token" },
          headers: { "Accept" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq("valid_resource" => false)
    end
  end
end
