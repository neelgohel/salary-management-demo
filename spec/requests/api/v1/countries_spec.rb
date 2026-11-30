require 'rails_helper'

RSpec.describe "Api::V1::Countries", type: :request do
  let!(:auth_employee) { create(:employee) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "GET /api/v1/countries" do
    it "returns all countries" do
      countries = [ create(:country), create(:country) ]

      get "/api/v1/countries", headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("data").pluck("id")).to match_array(countries.map(&:id) + [auth_employee.country_id])
    end
  end

  describe "POST /api/v1/countries" do
    it "creates a country and returns its record" do
      country = build(:country)
      post "/api/v1/countries", params: { country: { name: country.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body.dig("message")).to eq("Country created successfully")
      expect(body.dig("data", "name")).to eq(country.name)
    end

    it "rejects a blank name" do
      country = build(:country, name: "")

      expect {
        post "/api/v1/countries", params: { country: { name: country.name } }, as: :json, headers: auth_headers
      }.not_to change(Country, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name can't be blank")
    end

    it "rejects an existing name" do
      country = create(:country)

      expect {
        post "/api/v1/countries", params: { country: { name: country.name } }, as: :json, headers: auth_headers
      }.not_to change(Country, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name has already been taken")
    end
  end

  describe "PATCH /api/v1/countries/:id" do
    let!(:country) { create(:country) }

    it "updates a country and returns its record" do
      updated_country = build(:country)
      patch "/api/v1/countries/#{country.id}", params: { country: { name: updated_country.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.dig("message")).to eq("Country updated successfully")
      expect(body.dig("data", "id")).to eq(country.id)
      expect(body.dig("data", "name")).to eq(updated_country.name)
      expect(country.reload.name).to eq(updated_country.name)
    end

    it "rejects a blank name without changing the country" do
      original_name = country.name
      invalid_country = build(:country, name: "")
      patch "/api/v1/countries/#{country.id}", params: { country: { name: invalid_country.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name can't be blank")
      expect(country.reload.name).to eq(original_name)
    end

    it "rejects an existing name without changing the country" do
      original_name = country.name
      existing_country = create(:country)

      patch "/api/v1/countries/#{country.id}", params: { country: { name: existing_country.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name has already been taken")
      expect(country.reload.name).to eq(original_name)
    end
  end
end
