class Api::V1::CountriesController < Api::V1::BaseController
  def index
    render_success(Country.all)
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

  def country_params
    params.require(:country).permit(:name)
  end
end
