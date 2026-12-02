require "securerandom"

namespace :employees do
  desc "Generate 10,000 sample employees"
  task generate_sample: :environment do
    employee_count = 10_000
    batch_id = SecureRandom.uuid.delete("-")
    mobile_prefix = batch_id[0, 12].to_i(16)

    department_names = %w[Engineering Human\ Resources Finance Sales Operations]
    country_data = [
      { name: "India", currency: "₹" },
      { name: "United States", currency: "$" },
      { name: "United Kingdom", currency: "£" },
      { name: "Canada", currency: "C$" },
      { name: "Australia", currency: "A$" }
    ]
    designation_titles = [
      "Analyst",
      "Associate",
      "Specialist",
      "Coordinator",
      "Manager",
      "Senior Manager",
      "Director",
      "Senior Director",
      "Vice President",
      "Chief"
    ]
    first_names = %w[Alex Avery Cameron Casey Jordan Morgan Parker Quinn Riley Taylor]
    last_names = %w[Anderson Brown Carter Davis Evans Garcia Harris Jones Lee Morgan]

    departments = department_names.map do |name|
      department = Department.find_or_create_by(name: name)
      raise ActiveRecord::RecordInvalid, department unless department.persisted?

      department
    end
    countries = country_data.map do |country|
      country_record = Country.find_or_create_by(name: country[:name], currency: country[:currency])
      raise ActiveRecord::RecordInvalid, country_record unless country_record.persisted?

      country_record
    end

    designations_by_department = departments.index_with do |department|
      designation_titles.map do |title|
        designation_title = "Sample #{department.name} #{title}"
        designation = Designation.find_or_create_by(title: designation_title) do |record|
          record.department = department
        end
        raise ActiveRecord::RecordInvalid, designation unless designation.persisted?
        if designation.department_id != department.id
          raise "Designation #{designation.title.inspect} belongs to a different department"
        end

        designation
      end
    end

    employee_count.times do |index|
      department = departments[index % departments.length]
      designation = designations_by_department.fetch(department).fetch((index / departments.length) % designation_titles.length)
      country = countries[index % countries.length]
      employee_code = "SAMPLE-#{batch_id}-#{index.to_s.rjust(5, "0")}"
      mobile = mobile_prefix * employee_count + index
      first_name = Faker::Name.first_name
      last_name = Faker::Name.last_name
      email = "#{first_name}.#{last_name}#{(1..10).to_a.sample}@#{Faker::Internet.domain_name}".gsub(' ', '.').downcase
      personal_email = "#{first_name}.#{last_name}#{(11..20).to_a.sample}@#{Faker::Internet.domain_name}".gsub(' ', '.').downcase

      employee = Employee.find_or_create_by(employee_code: employee_code) do |record|
        record.assign_attributes(
          email: email,
          first_name: first_name,
          last_name: last_name,
          personal_email: personal_email,
          department: department,
          country: country,
          current_designation: designation,
          date_of_joining: Date.current - (index % 3_650).days,
          status: "active",
          mobile: mobile
        )
        record.password = SecureRandom.hex(32)
      end
      raise ActiveRecord::RecordInvalid, employee unless employee.persisted?

      employee_designation = EmployeeDesignation.find_or_create_by(
        employee: employee,
        designation: employee.current_designation,
        from_date: employee.date_of_joining
      )
      raise ActiveRecord::RecordInvalid, employee_designation unless employee_designation.persisted?

      puts "#{index} Record(s) created"
    end

    puts "Created #{employee_count} sample employees."
  end
end
