require 'rails_helper'

RSpec.describe "Api::V1::Invitations", type: :request do
  let(:employee) { create(:employee) }

  describe "GET /api/v1/employees/invitation/accept" do
    it "reports a valid resource for a known invitation token" do
      employee.invite!

      get "/api/v1/employees/invitation/accept",
          params: { invitation_token: employee.acceptance_token },
          headers: { "Accept" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq("valid_resource" => true)
    end

    it "reports an invalid resource for an unknown invitation token" do
      get "/api/v1/employees/invitation/accept",
          params: { invitation_token: "invalid-token" },
          headers: { "Accept" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq("valid_resource" => false)
    end
  end
end
