class Api::V1::PayComponentsController < Api::V1::BaseController
  def index
    pay_components = Country.find(params[:country_id])
                            .pay_components
                            .order(:id)
                            .page(params[:page])
                            .per(10)

    render_success(pay_components, meta: pagination_meta(pay_components))
  end

  private

  def pagination_meta(pay_components)
    {
      current_page: pay_components.current_page,
      total_pages: pay_components.total_pages,
      total_count: pay_components.total_count,
      per_page: pay_components.limit_value
    }
  end
end
