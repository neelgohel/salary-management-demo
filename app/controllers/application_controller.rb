class ApplicationController < ActionController::API
  def render_success(data, message = nil, status = :ok)
    render json: { message: message, data: data }, status: status
  end

  def render_error(message, status = :unprocessable_entity)
    render json: { message: message }, status: status
  end
end
