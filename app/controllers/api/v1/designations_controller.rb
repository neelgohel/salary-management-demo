class Api::V1::DesignationsController < Api::V1::BaseController
  def index
    render_success(Designation.all)
  end

  def create
    designation = Designation.new(designation_params)

    if designation.save
      render_success(designation, I18n.t("api.v1.designations.created"), :created)
    else
      render_error(designation.errors.full_messages)
    end
  end

  def update
    designation = Designation.find(params[:id])

    if designation.update(designation_params)
      render_success(designation, I18n.t("api.v1.designations.updated"))
    else
      render_error(designation.errors.full_messages)
    end
  end

  private

  def designation_params
    params.require(:designation).permit(:title, :department_id)
  end
end
