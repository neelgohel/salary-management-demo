class Api::V1::PasswordsController < Devise::PasswordsController
  include ActionController::MimeResponds

  def edit
    resource = resource_class.with_reset_password_token(params[:reset_password_token])
    render json: { valid_resource: resource&.id.present? }
  end

  respond_to :json
end
