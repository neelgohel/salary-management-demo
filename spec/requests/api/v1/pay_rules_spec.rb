require "rails_helper"

RSpec.describe "Api::V1::PayRules", type: :request do
  let!(:auth_employee) { create(:employee, is_full_admin: true) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "GET /api/v1/countries/:country_id/pay_components" do
    it "returns only pay components for the requested country with pagination metadata" do
      country = create(:country)
      component = PayComponent.create!(
        country: country,
        name: "Base Pay",
        calculation_type: "fixed",
        value: 4_000
      )
      PayComponent.create!(
        country: create(:country),
        name: "Other Base Pay",
        calculation_type: "fixed",
        value: 5_000
      )

      get "/api/v1/countries/#{country.id}/pay_components", headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data")).to contain_exactly(
        hash_including(
          "id" => component.id,
          "country_id" => country.id,
          "name" => "Base Pay",
          "calculation_type" => "fixed",
          "value" => 4_000.0
        )
      )
      expect(body.fetch("meta")).to eq(
        "current_page" => 1,
        "total_pages" => 1,
        "total_count" => 1,
        "per_page" => 10
      )
    end

    it "requires authentication" do
      get "/api/v1/countries/#{auth_employee.country_id}/pay_components"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/countries/:country_id/pay_deductions" do
    it "returns only pay deductions for the requested country with pagination metadata" do
      country = create(:country)
      deduction = PayDeduction.create!(
        country: country,
        name: "Insurance",
        calculation_type: "fixed",
        value: 500
      )
      PayDeduction.create!(
        country: create(:country),
        name: "Other Insurance",
        calculation_type: "fixed",
        value: 750
      )

      get "/api/v1/countries/#{country.id}/pay_deductions", headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data")).to contain_exactly(
        hash_including(
          "id" => deduction.id,
          "country_id" => country.id,
          "name" => "Insurance",
          "calculation_type" => "fixed",
          "value" => 500.0
        )
      )
      expect(body.fetch("meta")).to eq(
        "current_page" => 1,
        "total_pages" => 1,
        "total_count" => 1,
        "per_page" => 10
      )
    end

    it "requires authentication" do
      get "/api/v1/countries/#{auth_employee.country_id}/pay_deductions"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
