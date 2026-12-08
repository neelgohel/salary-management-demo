require "rails_helper"

RSpec.describe "Api::V1::EmployeeDesignations", type: :request do
  let!(:auth_employee) { create(:employee, is_full_admin: true) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "POST /api/v1/employees/:employee_id/employee_designations" do
    let(:employee) { create(:employee) }
    let(:designation) { create(:designation) }
    let(:params) do
      {
        employee_designation: {
          designation_id: designation.id,
          ctc: 1_200_000,
          from_date: "2024-01-15",
          to_date: "2024-12-31",
          is_current: true
        }
      }
    end

    it "creates a designation for the requested employee" do
      expect {
        post "/api/v1/employees/#{employee.id}/employee_designations",
             params: params,
             as: :json,
             headers: auth_headers
      }.to change(employee.employee_designations, :count).by(1)

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body.fetch("message")).to eq("Employee designation created successfully")
      expect(body.dig("data", "employee_id")).to eq(employee.id)
      expect(body.dig("data", "designation_id")).to eq(designation.id)
    end

    it "returns validation errors without creating an invalid designation" do
      invalid_params = params.deep_merge(employee_designation: { from_date: nil })

      expect {
        post "/api/v1/employees/#{employee.id}/employee_designations",
             params: invalid_params,
             as: :json,
             headers: auth_headers
      }.not_to change(EmployeeDesignation, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).fetch("message")).to include("From date can't be blank")
    end
  end

  describe "DELETE /api/v1/employees/:employee_id/employee_designations/:id" do
    it "deletes a designation belonging to the requested employee" do
      employee = create(:employee)
      employee_designation = create(:employee_designation, employee: employee)

      expect {
        delete "/api/v1/employees/#{employee.id}/employee_designations/#{employee_designation.id}",
               headers: auth_headers
      }.to change(EmployeeDesignation, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).fetch("message")).to eq("Employee designation deleted successfully")
    end

    it "does not delete a designation belonging to another employee" do
      employee = create(:employee)
      other_employee_designation = create(:employee_designation)

      expect {
        delete "/api/v1/employees/#{employee.id}/employee_designations/#{other_employee_designation.id}",
               headers: auth_headers
      }.not_to change(EmployeeDesignation, :count)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/v1/employees/:employee_id/employee_designations/:id" do
    let(:employee) { create(:employee) }
    let(:employee_designation) { create(:employee_designation, employee: employee) }

    it "updates a designation belonging to the requested employee" do
      patch "/api/v1/employees/#{employee.id}/employee_designations/#{employee_designation.id}",
            params: { employee_designation: { ctc: 1_500_000 } },
            as: :json,
            headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(employee_designation.reload.ctc).to eq(1_500_000)
      expect(JSON.parse(response.body).fetch("message")).to eq("Employee designation updated successfully")
    end

    it "returns validation errors without updating an invalid designation" do
      patch "/api/v1/employees/#{employee.id}/employee_designations/#{employee_designation.id}",
            params: { employee_designation: { ctc: nil } },
            as: :json,
            headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(employee_designation.reload.ctc).to eq(1_200_000)
      expect(JSON.parse(response.body).fetch("message")).to include("Ctc can't be blank")
    end

    it "does not update a designation belonging to another employee" do
      other_employee_designation = create(:employee_designation)

      patch "/api/v1/employees/#{employee.id}/employee_designations/#{other_employee_designation.id}",
            params: { employee_designation: { ctc: 1_500_000 } },
            as: :json,
            headers: auth_headers

      expect(response).to have_http_status(:not_found)
      expect(other_employee_designation.reload.ctc).to eq(1_200_000)
    end
  end

  describe "GET /api/v1/employees/:employee_id/employee_designations" do
    it "returns only the requested employee's designation history" do
      employee = create(:employee, date_of_joining: Date.new(2022, 1, 1))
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
      employee = create(:employee, date_of_joining: Date.new(2000, 1, 1))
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
