class Api::V1::CountriesController < Api::V1::BaseController
  def index
    countries = country_scope.order(:id).page(params[:page]).per(10)
    render_success(countries, meta: pagination_meta(countries))
  end

  def create
    country = Country.new(country_params)

    if country.save
      render_success(country, I18n.t("api.v1.countries.created"), :created)
    else
      render_error(country.errors.full_messages)
    end
  end

  def update
    country = Country.find(params[:id])

    if country.update(country_params)
      render_success(country, I18n.t("api.v1.countries.updated"))
    else
      render_error(country.errors.full_messages)
    end
  end

  private

  def country_scope
    scope = Country.all

    if params[:search].present?
      search = "%#{Country.sanitize_sql_like(params[:search].to_s)}%"
      scope = scope.where("name ILIKE :search", search: search)
    end

    scope
  end

  def pagination_meta(countries)
    {
      current_page: countries.current_page,
      total_pages: countries.total_pages,
      total_count: countries.total_count,
      per_page: countries.limit_value
    }
  end

  def country_params
    params.require(:country).permit(:name, :currency)
  end
end
