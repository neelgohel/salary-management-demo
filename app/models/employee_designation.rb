class EmployeeDesignation < ApplicationRecord
  belongs_to :employee
  belongs_to :designation

  validates :from_date, presence: true
  validates :employee_id, uniqueness: {
    scope: %i[designation_id from_date to_date]
  }
  validates :ctc, presence: true
  validates :is_current, inclusion: { in: [ true, false ] }
  validates :is_current, uniqueness: { scope: :employee_id }, if: :is_current?

  validate :date_range_must_not_overlap

  private

  def date_range_must_not_overlap
    return if employee_id.blank? || from_date.blank?

    overlapping_records = self.class.where(employee_id: employee_id)
    overlapping_records = overlapping_records.where.not(id: id) if persisted?
    overlapping_records = overlapping_records.where("from_date <= ?", to_date) if to_date.present?
    overlapping_records = overlapping_records.where("to_date IS NULL OR to_date >= ?", from_date)

    errors.add(:from_date, "overlaps with another designation for this employee") if overlapping_records.exists?
  end
end
