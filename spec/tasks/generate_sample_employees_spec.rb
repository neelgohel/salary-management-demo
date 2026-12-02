require "rails_helper"
require "rake"

RSpec.describe "employees:generate_sample" do
  before do
    Rails.application.load_tasks unless Rake::Task.task_defined?("employees:generate_sample")
    Rake::Task["employees:generate_sample"].reenable
  end

  it "creates 10,000 employees with department-matched designations" do
    previous_max_id = Employee.maximum(:id) || 0

    Rake::Task["employees:generate_sample"].invoke

    employees = Employee.where("employees.id > ?", previous_max_id)

    expect(employees.count).to eq(10_000)
    expect(employees.distinct.count(:department_id)).to be >= 5
    expect(employees.distinct.count(:country_id)).to be >= 5
    expect(Designation.distinct.count(:title)).to be >= 50
    expect(
      employees.joins(:current_designation)
        .where("employees.department_id != designations.department_id")
        .count
    ).to eq(0)
    expect(employees.joins(:employee_designations).count).to eq(10_000)
    expect(
      employees.joins(:employee_designations)
        .where(
          "employee_designations.designation_id != employees.current_designation_id " \
          "OR employee_designations.from_date != employees.date_of_joining"
        )
        .count
    ).to eq(0)
  end
end
