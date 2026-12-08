class Api::V1::PayDeductionsController < Api::V1::BaseController
  def index
    pay_deductions = Country.find(params[:country_id])
                            .pay_deductions
                            .order(:id)
                            .page(params[:page])
                            .per(10)

    render_success(pay_deductions, meta: pagination_meta(pay_deductions))
  end

  private

  def pagination_meta(pay_deductions)
    {
      current_page: pay_deductions.current_page,
      total_pages: pay_deductions.total_pages,
      total_count: pay_deductions.total_count,
      per_page: pay_deductions.limit_value
    }
  end
end
