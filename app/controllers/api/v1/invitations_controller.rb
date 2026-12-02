class Api::V1::InvitationsController < Devise::InvitationsController
  include ActionController::MimeResponds

  def edit
    render json: { valid_resource: resource.present? }
  end

  respond_to :json
end
