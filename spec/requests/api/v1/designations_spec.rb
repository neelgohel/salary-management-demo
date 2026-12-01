require 'rails_helper'

RSpec.describe "Api::V1::Designations", type: :request do
  let!(:auth_employee) { create(:employee) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "GET /api/v1/designations" do
    it "returns all designations" do
      designations = [ create(:designation), create(:designation) ]

      get "/api/v1/designations", headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("data").pluck("id")).to match_array(designations.map(&:id) + [auth_employee.current_designation_id])
    end
  end

  describe "POST /api/v1/designations" do
    it "creates a designation and returns its record" do
      designation = build(:designation, department: create(:department))
      post "/api/v1/designations",
           params: { designation: { title: designation.title, department_id: designation.department_id } },
           as: :json,
           headers: auth_headers

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body.dig("message")).to eq("Designation created successfully")
      expect(body.dig("data", "title")).to eq(designation.title)
    end

    it "rejects a blank title" do
      designation = build(:designation, title: "")

      expect {
        post "/api/v1/designations", params: { designation: { title: designation.title } }, as: :json, headers: auth_headers
      }.not_to change(Designation, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Title can't be blank")
    end

    it "rejects an existing title" do
      designation = create(:designation)

      expect {
        post "/api/v1/designations", params: { designation: { title: designation.title } }, as: :json, headers: auth_headers
      }.not_to change(Designation, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Title has already been taken")
    end
  end

  describe "PATCH /api/v1/designations/:id" do
    let!(:designation) { create(:designation) }

    it "updates a designation and returns its record" do
      updated_designation = build(:designation)
      patch "/api/v1/designations/#{designation.id}", params: { designation: { title: updated_designation.title } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.dig("message")).to eq("Designation updated successfully")
      expect(body.dig("data", "id")).to eq(designation.id)
      expect(body.dig("data", "title")).to eq(updated_designation.title)
      expect(designation.reload.title).to eq(updated_designation.title)
    end

    it "rejects a blank title without changing the designation" do
      original_title = designation.title
      invalid_designation = build(:designation, title: "")
      patch "/api/v1/designations/#{designation.id}", params: { designation: { title: invalid_designation.title } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Title can't be blank")
      expect(designation.reload.title).to eq(original_title)
    end

    it "rejects an existing title without changing the designation" do
      original_title = designation.title
      existing_designation = create(:designation)

      patch "/api/v1/designations/#{designation.id}", params: { designation: { title: existing_designation.title } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Title has already been taken")
      expect(designation.reload.title).to eq(original_title)
    end
  end
end
