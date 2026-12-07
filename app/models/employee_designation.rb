class EmployeeDesignation < ApplicationRecord
  belongs_to :employee
  belongs_to :designation

  validates :from_date, presence: true
  validates :employee_id, uniqueness: {
    scope: %i[designation_id from_date to_date]
  }
  validates :ctc, presence: true
  validates :is_current, inclusion: { in: [ true, false ] }

  validate :from_date_is_on_or_before_to_date
  validate :dates_are_within_employment_period
  validate :date_range_must_not_overlap

  private

  def from_date_is_on_or_before_to_date
    return if from_date.blank? || to_date.blank? || from_date <= to_date

    errors.add(:from_date, "must be on or before to date")
  end

  def dates_are_within_employment_period
    return if employee.blank?

    date_of_joining = employee.date_of_joining
    date_of_exit = employee.date_of_exit

    if from_date.present? && date_of_joining.present? && from_date < date_of_joining
      errors.add(:from_date, "cannot be before employee's date of joining")
    end
    if to_date.present? && date_of_joining.present? && to_date < date_of_joining
      errors.add(:to_date, "cannot be before employee's date of joining")
    end
    if from_date.present? && date_of_exit.present? && from_date > date_of_exit
      errors.add(:from_date, "cannot be after employee's date of exit")
    end
    if to_date.present? && date_of_exit.present? && to_date > date_of_exit
      errors.add(:to_date, "cannot be after employee's date of exit")
    end
  end

  def date_range_must_not_overlap
    return if employee_id.blank? || from_date.blank?

    overlapping_records = self.class.where(employee_id: employee_id)
    overlapping_records = overlapping_records.where.not(id: id) if persisted?
    overlapping_records = overlapping_records.where("from_date <= ?", to_date) if to_date.present?
    overlapping_records = overlapping_records.where("to_date IS NULL OR to_date >= ?", from_date)

    errors.add(:from_date, "overlaps with another designation for this employee") if overlapping_records.exists?
  end
end
