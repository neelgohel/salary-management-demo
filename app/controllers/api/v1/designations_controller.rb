class Api::V1::DesignationsController < Api::V1::BaseController
  def index
    designations = designation_scope.order(:id).page(params[:page]).per(10)
    render_success(designations, meta: pagination_meta(designations))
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

  def designation_scope
    scope = Designation.all

    if params[:search].present?
      search = "%#{Designation.sanitize_sql_like(params[:search].to_s)}%"
      scope = scope.where("title ILIKE :search", search: search)
    end

    scope = scope.where(department_id: params[:department_id]) if params[:department_id].present?

    scope
  end

  def pagination_meta(designations)
    {
      current_page: designations.current_page,
      total_pages: designations.total_pages,
      total_count: designations.total_count,
      per_page: designations.limit_value
    }
  end

  def designation_params
    params.require(:designation).permit(:title, :department_id)
  end
end
