hr_department = Department.find_or_create_by(name: 'HR')
country = Country.find_or_create_by(name: 'India')
designation = Designation.find_or_create_by(title: 'HR Manager', department: hr_department)
emp = Employee.find_or_create_by(email: 'admin@example.com')
emp.password = 'Password@123'
emp.assign_attributes(
  employee_code: '1',
  first_name: 'John',
  last_name: 'Doe',
  personal_email: 'admin-pe@example.com',
  department_id: hr_department.id,
  country_id: country.id,
  current_designation_id: designation.id,
  date_of_joining: 1.year.ago,
  status: 0,
  mobile: '1234567890'
)
emp.save!
if emp.valid? && designation.valid? 
  EmployeeDesignation.find_or_create_by(employee: emp, designation: designation, from_date: emp.date_of_joining)
end



emp = Employee.find_or_create_by(email: 'admin3@example.com')
emp.assign_attributes(
  employee_code: '3',
  first_name: 'John',
  last_name: 'Doe',
  personal_email: 'admin-pe3@example.com',
  department_id: hr_department.id,
  country_id: country.id,
  current_designation_id: designation.id,
  date_of_joining: 1.year.ago,
  status: 0,
  mobile: '1234567892'
)
emp.password = SecureRandom.hex(10)
emp.save!
# DeviseInvitable::Invitation.where(invitable: emp).update_all(resource_created_at: emp.created_at)
if emp.valid? && designation.valid? 
  EmployeeDesignation.find_or_create_by(employee: emp, designation: designation, from_date: emp.date_of_joining)
end