class Api::V1::InvitationsController < Devise::InvitationsController
  include ActionController::MimeResponds

  skip_before_action :resource_from_invitation_token, only: :edit

  def edit
    resource = resource_class.find_by_invitation_token(params[:invitation_token], true)
    render json: { valid_resource: resource.present? }
  end

  respond_to :json
end
