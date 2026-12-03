class Payslip < ApplicationRecord
  belongs_to :employee
  has_many :payslip_line_items, dependent: :destroy

  validates :employee_id, :from_date, :to_date, :lop_days, presence: true
  validates :lop_days, numericality: { greater_than_or_equal_to: 0 }

  validate :dates_are_in_same_month
  validate :from_date_is_not_in_future
  validate :from_date_is_not_after_to_date
  validate :employee_has_no_payslip_for_from_date_month

  private

  def from_date_is_not_in_future
    return if from_date.blank? || from_date <= Date.current

    errors.add(:from_date, "cannot be in the future")
  end

  def dates_are_in_same_month
    return if from_date.blank? || to_date.blank?
    return if from_date.year == to_date.year && from_date.month == to_date.month

    errors.add(:to_date, "must be in the same month as from date")
  end

  def from_date_is_not_after_to_date
    return if from_date.blank? || to_date.blank? || from_date <= to_date

    errors.add(:from_date, "must be on or before to date")
  end

  def employee_has_no_payslip_for_from_date_month
    return if employee_id.blank? || from_date.blank?

    existing_payslips = self.class.where(
      employee_id: employee_id,
      from_date: from_date.beginning_of_month..from_date.end_of_month
    )
    existing_payslips = existing_payslips.where.not(id: id) if persisted?
    errors.add(:from_date, :taken) if existing_payslips.exists?
  end
end
