require "rails_helper"

RSpec.describe "API routes", type: :routing do
  it "routes employee-designation index under an employee" do
    expect(get: "/api/v1/employees/1/employee_designations").to route_to(
      controller: "api/v1/employee_designations",
      action: "index",
      employee_id: "1"
    )
  end

  it "routes payslip index under an employee" do
    expect(get: "/api/v1/employees/1/payslips").to route_to(
      controller: "api/v1/payslips",
      action: "index",
      employee_id: "1"
    )
  end

  it "routes payslip-line-item index under an employee and payslip" do
    expect(get: "/api/v1/employees/1/payslips/2/payslip_line_items").to route_to(
      controller: "api/v1/payslip_line_items",
      action: "index",
      employee_id: "1",
      payslip_id: "2"
    )
  end

  it "does not expose REST destroy routes" do
    %w[employees designations countries departments].each do |resource|
      expect(delete: "/api/v1/#{resource}/1").not_to be_routable
    end
  end

  it "preserves Devise sign-out" do
    expect(delete: "/api/v1/employees/sign_out").to route_to(
      controller: "api/v1/sessions",
      action: "destroy"
    )
  end
end
