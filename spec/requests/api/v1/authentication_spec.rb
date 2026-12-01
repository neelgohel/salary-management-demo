require 'rails_helper'

RSpec.describe "Api::V1::Authentication", type: :request do
  let!(:employee) { create(:employee) }
  let(:credentials) { { employee: { email: employee.email, password: "password" } } }

  describe "POST /api/v1/employees/sign_in" do
    it "returns a JWT that authorizes API requests" do
      post "/api/v1/employees/sign_in", params: credentials, as: :json

      token = response.headers["Authorization"]
      expect(response).to have_http_status(:success)
      expect(token).to match(/\ABearer \S+\z/)

      get "/api/v1/countries", headers: { "Authorization" => token }

      expect(response).to have_http_status(:ok)
    end

    it "rejects invalid credentials" do
      post "/api/v1/employees/sign_in",
           params: { employee: { email: employee.email, password: "wrong-password" } },
           as: :json

      expect(response).to have_http_status(:unauthorized)
      expect(response.headers["Authorization"]).to be_nil
    end
  end

  describe "DELETE /api/v1/employees/sign_out" do
    it "revokes the JWT so it can no longer authorize API requests" do
      post "/api/v1/employees/sign_in", params: credentials, as: :json
      token = response.headers["Authorization"]

      expect do
        delete "/api/v1/employees/sign_out", headers: { "Authorization" => token }, as: :json
      end.to change(JwtDenylist, :count).by(1)

      get "/api/v1/countries", headers: { "Authorization" => token }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  it "rejects API requests without a JWT" do
    get "/api/v1/countries"

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects API requests with an invalid JWT" do
    get "/api/v1/countries", headers: { "Authorization" => "Bearer invalid-token" }

    expect(response).to have_http_status(:unauthorized)
  end
end
