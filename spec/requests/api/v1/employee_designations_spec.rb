require "rails_helper"

RSpec.describe "Api::V1::EmployeeDesignations", type: :request do
  let!(:auth_employee) { create(:employee) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "GET /api/v1/employees/:employee_id/employee_designations" do
    it "returns only the requested employee's designation history" do
      employee = create(:employee)
      first_designation = create(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: Date.new(2023, 1, 1),
        to_date: Date.new(2023, 12, 31),
        is_current: false
      )
      second_designation = create(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: Date.new(2024, 1, 1),
        to_date: Date.new(2024, 12, 31),
        is_current: false
      )
      create(:employee_designation, employee: create(:employee))

      get "/api/v1/employees/#{employee.id}/employee_designations", headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data").pluck("id")).to eq([ first_designation.id, second_designation.id ])
      expect(body.fetch("meta")).to eq(
        "current_page" => 1,
        "total_pages" => 1,
        "total_count" => 2,
        "per_page" => 10
      )
    end

    it "paginates designation history and reports metadata" do
      employee = create(:employee)
      employee_designations = 11.times.map do |index|
        from_date = Date.new(2000 + index, 1, 1)
        create(
          :employee_designation,
          employee: employee,
          designation: create(:designation),
          from_date: from_date,
          to_date: Date.new(2000 + index, 12, 31),
          is_current: false
        )
      end

      get "/api/v1/employees/#{employee.id}/employee_designations", params: { page: 2 }, headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data").pluck("id")).to eq([ employee_designations.last.id ])
      expect(body.fetch("meta")).to eq(
        "current_page" => 2,
        "total_pages" => 2,
        "total_count" => 11,
        "per_page" => 10
      )
    end

    it "returns not found for an unknown employee" do
      get "/api/v1/employees/0/employee_designations", headers: auth_headers

      expect(response).to have_http_status(:not_found)
    end
  end
end
