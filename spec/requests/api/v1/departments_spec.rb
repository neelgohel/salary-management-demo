require 'rails_helper'

RSpec.describe "Api::V1::Departments", type: :request do
  let!(:auth_employee) { create(:employee, is_full_admin: true) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "GET /api/v1/departments" do
    it "returns all departments" do
      current_designation = create(:designation)
      create(
        :employee_designation,
        employee: auth_employee,
        designation: current_designation,
        is_current: true
      )
      departments = [ create(:department), create(:department) ]

      get "/api/v1/departments", headers: auth_headers

      expect(response).to have_http_status(:ok)
      expected_ids = departments.map(&:id) + [current_designation.department_id]
      expect(JSON.parse(response.body).dig("data").pluck("id")).to match_array(expected_ids)
    end

    it "searches department names case-insensitively" do
      department = create(:department, name: "People Operations")
      create(:department, name: "Finance")

      get "/api/v1/departments", params: { search: "OPER" }, headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).fetch("data").pluck("id")).to eq([ department.id ])
    end

    it "paginates departments and reports metadata" do
      departments = 10.times.map { create(:department) }
      last_department = create(:department)

      get "/api/v1/departments", params: { page: 2 }, headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data").pluck("id")).to eq([ last_department.id ])
      expect(body.fetch("meta")).to eq(
        "current_page" => 2,
        "total_pages" => 2,
        "total_count" => departments.size + 1,
        "per_page" => 10
      )
    end
  end

  describe "POST /api/v1/departments" do
    it "creates a department and returns its record" do
      department = build(:department)
      post "/api/v1/departments", params: { department: { name: department.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body.dig("message")).to eq("Department created successfully")
      expect(body.dig("data", "name")).to eq(department.name)
    end

    it "rejects a blank name" do
      department = build(:department, name: "")

      expect {
        post "/api/v1/departments", params: { department: { name: department.name } }, as: :json, headers: auth_headers
      }.not_to change(Department, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name can't be blank")
    end

    it "rejects an existing name" do
      department = create(:department)

      expect {
        post "/api/v1/departments", params: { department: { name: department.name } }, as: :json, headers: auth_headers
      }.not_to change(Department, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name has already been taken")
    end
  end

  describe "PATCH /api/v1/departments/:id" do
    let!(:department) { create(:department) }

    it "updates a department and returns its record" do
      updated_department = build(:department)
      patch "/api/v1/departments/#{department.id}", params: { department: { name: updated_department.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.dig("message")).to eq("Department updated successfully")
      expect(body.dig("data", "id")).to eq(department.id)
      expect(body.dig("data", "name")).to eq(updated_department.name)
      expect(department.reload.name).to eq(updated_department.name)
    end

    it "rejects a blank name without changing the department" do
      original_name = department.name
      invalid_department = build(:department, name: "")
      patch "/api/v1/departments/#{department.id}", params: { department: { name: invalid_department.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name can't be blank")
      expect(department.reload.name).to eq(original_name)
    end

    it "rejects an existing name without changing the department" do
      original_name = department.name
      existing_department = create(:department)

      patch "/api/v1/departments/#{department.id}", params: { department: { name: existing_department.name } }, as: :json, headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).dig("message")).to include("Name has already been taken")
      expect(department.reload.name).to eq(original_name)
    end
  end
end
