hr_department = Department.find_or_create_by(name: 'HR')
country = Country.find_or_create_by(name: 'India', currency: '₹')
designation = Designation.find_or_create_by(title: 'HR Manager', department: hr_department)
emp = Employee.find_or_create_by(email: 'admin@example.com')
emp.password = 'Password@123'
emp.assign_attributes(
  employee_code: '1',
  first_name: 'John',
  last_name: 'Doe',
  personal_email: 'admin-pe@example.com',
  country_id: country.id,
  date_of_joining: 1.year.ago,
  status: 0,
  mobile: '1234567890'
)
emp.save!
if emp.valid? && designation.valid?
  EmployeeDesignation.find_or_create_by(
    employee: emp, designation: designation,
    from_date: emp.date_of_joining,
    is_current: true, ctc: (10_00_000..25_00_000).to_a.sample
  )
end



