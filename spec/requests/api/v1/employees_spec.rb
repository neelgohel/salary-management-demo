require 'rails_helper'

RSpec.describe "Api::V1::Employees", type: :request do
  let!(:auth_employee) { create(:employee) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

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
  end
end
