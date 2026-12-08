require 'rails_helper'

RSpec.describe "Api::V1::Employees", type: :request do
  let!(:auth_employee) { create(:employee, is_full_admin: true) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "POST /api/v1/employees" do
    let(:country) { create(:country) }
    let(:employee_attributes) do
      {
        email: "alex.morgan@example.com",
        employee_code: "EMP-100",
        first_name: "Alex",
        last_name: "Morgan",
        personal_email: "alex.personal@example.com",
        country_id: country.id,
        date_of_joining: "2023-01-01",
        date_of_exit: nil,
        status: "active",
        mobile: 1_555_000_1234
      }
    end

    it "creates an employee with multiple designations and returns the serialized record" do
      first_designation = create(:designation)
      second_designation = create(:designation)
      params = {
        employee: employee_attributes.merge(
          employee_designations: [
            {
              designation_id: first_designation.id,
              ctc: 1_200_000,
              from_date: "2023-01-01",
              to_date: "2023-12-31",
              is_current: false
            },
            {
              designation_id: second_designation.id,
              ctc: 1_500_000,
              from_date: "2024-01-01",
              to_date: nil,
              is_current: true
            }
          ]
        )
      }

      expect {
        post "/api/v1/employees", params: params, as: :json, headers: auth_headers
      }.to change(Employee, :count).by(1)
        .and change(EmployeeDesignation, :count).by(2)

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      employee = Employee.find_by!(employee_code: "EMP-100")
      expect(body.fetch("message")).to eq("Employee created successfully")
      expect(body.dig("data", "id")).to eq(employee.id)
      expect(employee.attributes).to include(
        "email" => "alex.morgan@example.com",
        "employee_code" => "EMP-100",
        "first_name" => "Alex",
        "last_name" => "Morgan",
        "personal_email" => "alex.personal@example.com",
        "country_id" => country.id,
        "date_of_joining" => Date.new(2023, 1, 1),
        "date_of_exit" => nil,
        "status" => "active",
        "mobile" => 1_555_000_1234
      )
      expect(employee.employee_designations.order(:from_date).pluck(
        :designation_id, :ctc, :from_date, :to_date, :is_current
      )).to eq(
        [
          [ first_designation.id, 1_200_000, Date.new(2023, 1, 1), Date.new(2023, 12, 31), false ],
          [ second_designation.id, 1_500_000, Date.new(2024, 1, 1), nil, true ]
        ]
      )
      expect(body.dig("data").keys).not_to include("encrypted_password", "reset_password_token", "unlock_token")
    end

    it "creates an employee without designation records when none are provided" do
      expect {
        post "/api/v1/employees",
             params: { employee: employee_attributes },
             as: :json,
             headers: auth_headers
      }.to change(Employee, :count).by(1)
        .and change(EmployeeDesignation, :count).by(0)

      expect(response).to have_http_status(:created)
    end

    it "does not create an employee or designations when employee validation fails" do
      params = { employee: employee_attributes.merge(first_name: "") }

      expect {
        post "/api/v1/employees", params: params, as: :json, headers: auth_headers
      }.not_to change(Employee, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).fetch("message")).to include("First name can't be blank")
    end

    it "does not persist the employee when a nested designation is invalid" do
      designation = create(:designation)
      params = {
        employee: employee_attributes.merge(
          employee_designations: [
            {
              designation_id: designation.id,
              ctc: 1_200_000,
              from_date: nil,
              to_date: nil,
              is_current: true
            }
          ]
        )
      }

      expect {
        post "/api/v1/employees", params: params, as: :json, headers: auth_headers
      }.to change(Employee, :count).by(0)
        .and change(EmployeeDesignation, :count).by(0)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).fetch("message")).to include("Employee designations from date can't be blank")
    end

    it "requires the Devise login email" do
      params = { employee: employee_attributes.except(:email) }

      expect {
        post "/api/v1/employees", params: params, as: :json, headers: auth_headers
      }.not_to change(Employee, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).fetch("message")).to include("Email can't be blank")
    end

    it "requires authentication" do
      employee_count = Employee.count

      post "/api/v1/employees", params: { employee: employee_attributes }, as: :json

      expect(response).to have_http_status(:unauthorized)
      expect(Employee.count).to eq(employee_count)
    end
  end

  describe "GET /api/v1/employees" do
    it "returns serialized employees without authentication secrets" do
      employee = create(:employee)

      get "/api/v1/employees", headers: auth_headers

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body).fetch("data")
      expect(data.pluck("id")).to match_array([ auth_employee.id, employee.id ])
      expect(data.first.keys).not_to include("encrypted_password", "reset_password_token", "unlock_token")
      expect(JSON.parse(response.body).fetch("meta")).to include(
        "current_page" => 1,
        "total_pages" => 1,
        "total_count" => 2,
        "per_page" => 10
      )
    end

    it "loads serialized associations without issuing per-employee queries" do
      department = create(:department)
      country = create(:country)
      designation = create(:designation, department: department)
      3.times do
        create(
          :employee,
          country: country,
        )
      end

      sql_queries = []
      subscriber = lambda do |_name, _start, _finish, _id, payload|
        sql_queries << payload[:sql] unless payload[:name] == "SCHEMA"
      end

      ActiveSupport::Notifications.subscribed(subscriber, "sql.active_record") do
        get "/api/v1/employees", headers: auth_headers
      end

      association_queries = sql_queries.select do |sql|
        sql.match?(/FROM "?((departments)|(countries)|(designations))"?/i)
      end

      expect(response).to have_http_status(:ok)
      expect(association_queries.size).to be <= 4
    end

    it "searches first name, last name, and email case-insensitively" do
      first_name_match = create(:employee, first_name: "Alicia")
      last_name_match = create(:employee, last_name: "Smithson")
      email_match = create(:employee, email: "partial-match@example.com")

      {
        "lic" => first_name_match,
        "mith" => last_name_match,
        "MATCH@EXAMPLE" => email_match
      }.each do |search, employee|
        get "/api/v1/employees", params: { search: search }, headers: auth_headers

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body).fetch("data").pluck("id")).to eq([ employee.id ])
      end
    end

    it "filters by country and current designation IDs" do
      department = create(:department)
      country = create(:country)
      designation = create(:designation, department: department)
      matching_employee = create(
        :employee,
        country: country
      )
      create(
        :employee_designation,
        employee: matching_employee,
        designation: designation,
        is_current: true
      )

      other_designation_employee = create(:employee, country: country)
      create(
        :employee_designation,
        employee: other_designation_employee,
        designation: create(:designation),
        is_current: true
      )

      other_country_employee = create(:employee, country: create(:country))
      create(
        :employee_designation,
        employee: other_country_employee,
        designation: designation,
        is_current: true
      )

      get "/api/v1/employees",
          params: {
            search: "orga",
            country_id: country.id,
            designation_id: designation.id
          },
          headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).fetch("data").pluck("id")).to eq([ matching_employee.id ])
    end

    it "paginates results and reports pagination metadata" do
      9.times { create(:employee) }
      second_page_employee = create(:employee)

      get "/api/v1/employees", params: { page: 1, per_page: 2 }, headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).fetch("data").size).to eq(10)

      get "/api/v1/employees", params: { page: 2, per_page: 2 }, headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data").pluck("id")).to eq([ second_page_employee.id ])
      expect(body.fetch("meta")).to eq(
        "current_page" => 2,
        "total_pages" => 2,
        "total_count" => 11,
        "per_page" => 10
      )
    end
  end

  describe "GET /api/v1/employees/:id" do
    it "returns the requested employee" do
      employee = create(:employee)

      get "/api/v1/employees/#{employee.id}", headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).fetch("data")).to include("id" => employee.id)
    end

    it "allows employees to view their own record but not another employee's" do
      employee = create(:employee)
      other_employee = create(:employee)
      headers = jwt_headers_for(employee)

      get "/api/v1/employees/#{employee.id}", headers: headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("data", "id")).to eq(employee.id)

      get "/api/v1/employees/#{other_employee.id}", headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body).fetch("message")).to eq("You do not have access")
    end
  end

  describe "GET /api/v1/employees/current" do
    it "returns the authenticated employee's own record" do
      employee = create(:employee)

      get "/api/v1/employees/current", headers: jwt_headers_for(employee)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("data", "id")).to eq(employee.id)
    end
  end
end
