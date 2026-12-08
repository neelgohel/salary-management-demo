require "rails_helper"

RSpec.describe "Api::V1::Payslips", type: :request do
  let!(:auth_employee) { create(:employee, is_full_admin: true) }
  let(:auth_headers) { jwt_headers_for(auth_employee) }

  describe "POST /api/v1/employees/:employee_id/payslips" do
    let(:employee) { create(:employee) }
    let!(:employee_designation) do
      create(:employee_designation, employee: employee, ctc: 1_200_000)
    end
    let!(:pay_component) do
      PayComponent.create!(
        country: employee.country,
        name: "Base Pay",
        calculation_type: "fixed",
        value: 4_000
      )
    end
    let!(:pay_deduction) do
      PayDeduction.create!(
        country: employee.country,
        name: "Insurance",
        calculation_type: "fixed",
        value: 500
      )
    end
    let(:payslip_params) do
      {
        payslip: {
          from_date: "2024-04-01",
          to_date: "2024-04-30",
          lop_days: 0
        }
      }
    end

    it "generates a payslip for the requested employee" do
      expect {
        post "/api/v1/employees/#{employee.id}/payslips",
             params: payslip_params,
             as: :json,
             headers: auth_headers
      }.to change(Payslip, :count).by(1)

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body.fetch("message")).to eq("Payslip created successfully")
      expect(body.fetch("data")).to include(
        "employee_id" => employee.id,
        "from_date" => "2024-04-01",
        "to_date" => "2024-04-30",
        "lop_days" => 0.0
      )
    end

    it "returns validation errors for invalid payslip attributes" do
      invalid_params = payslip_params.deep_merge(payslip: { lop_days: -1 })

      expect {
        post "/api/v1/employees/#{employee.id}/payslips",
             params: invalid_params,
             as: :json,
             headers: auth_headers
      }.not_to change(Payslip, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).fetch("message")).to include("Lop days must be greater than or equal to 0")
    end

    it "returns a payslip error when pay components or deductions are missing" do
      pay_deduction.destroy!

      expect {
        post "/api/v1/employees/#{employee.id}/payslips",
             params: payslip_params,
             as: :json,
             headers: auth_headers
      }.not_to change(Payslip, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).fetch("message")).to include(
        "Cannot generate payslip without pay components or deductions"
      )
    end

    it "returns record validation errors when the generated payslip cannot be saved" do
      invalid_payslip = build(:payslip, employee: employee)
      invalid_payslip.errors.add(:base, "Payslip could not be saved")
      generator = instance_double(EmployeePayslip::PayslipGeneratorService)
      record_invalid = ActiveRecord::RecordInvalid.new(invalid_payslip)
      allow(EmployeePayslip::PayslipGeneratorService).to receive(:new).and_return(generator)
      allow(generator).to receive(:generate).and_raise(record_invalid)

      post "/api/v1/employees/#{employee.id}/payslips",
           params: payslip_params,
           as: :json,
           headers: auth_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body).fetch("message")).to include("Payslip could not be saved")
    end
  end

  describe "GET /api/v1/employees/:employee_id/payslips" do
    let(:employee) { create(:employee) }

    it "returns the employee's serialized payslips with pagination metadata" do
      payslip = create(:payslip, employee: employee)
      create(:payslip, employee: auth_employee)

      get "/api/v1/employees/#{employee.id}/payslips", headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data")).to contain_exactly(
        hash_including(
          "id" => payslip.id,
          "employee_id" => employee.id,
          "from_date" => "2024-01-01",
          "to_date" => "2024-01-31",
          "lop_days" => 0.0
        )
      )
      expect(body.fetch("meta")).to eq(
        "current_page" => 1,
        "total_pages" => 1,
        "total_count" => 1,
        "per_page" => 10
      )
    end

    it "paginates the employee's payslips with the most recent period first" do
      payslips = (1..11).map do |month|
        create(
          :payslip,
          employee: employee,
          from_date: Date.new(2024, month, 1),
          to_date: Date.new(2024, month, 28)
        )
      end

      get "/api/v1/employees/#{employee.id}/payslips", params: { page: 2 }, headers: auth_headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.fetch("data").pluck("id")).to eq([ payslips.first.id ])
      expect(body.fetch("meta")).to eq(
        "current_page" => 2,
        "total_pages" => 2,
        "total_count" => 11,
        "per_page" => 10
      )
    end

    it "returns not found when the employee does not exist" do
      get "/api/v1/employees/0/payslips", headers: auth_headers

      expect(response).to have_http_status(:not_found)
    end

    it "requires authentication" do
      get "/api/v1/employees/#{employee.id}/payslips"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/employees/:employee_id/payslips/:payslip_id/payslip_line_items" do
    it "returns serialized line items for the employee's payslip" do
      employee = create(:employee)
      payslip = create(:payslip, employee: employee)
      other_payslip = create(:payslip)
      country = create(:country)
      component = PayComponent.create!(
        name: "Base Pay",
        calculation_type: "fixed",
        value: 1_000,
        country: country
      )
      matching_item = PayslipLineItem.create!(
        payslip: payslip,
        line_item: component,
        amount: 1_000
      )
      PayslipLineItem.create!(
        payslip: other_payslip,
        line_item: component,
        amount: 1_000
      )

      get "/api/v1/employees/#{employee.id}/payslips/#{payslip.id}/payslip_line_items",
          headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).fetch("data")).to contain_exactly(
        hash_including(
          "id" => matching_item.id,
          "payslip_id" => payslip.id,
          "line_item_type" => "PayComponent",
          "line_item_id" => component.id,
          "amount" => 1_000.0
        )
      )
    end

    it "returns not found when the payslip is not owned by the employee" do
      employee = create(:employee)
      payslip = create(:payslip)

      get "/api/v1/employees/#{employee.id}/payslips/#{payslip.id}/payslip_line_items",
          headers: auth_headers

      expect(response).to have_http_status(:not_found)
    end
  end
end
