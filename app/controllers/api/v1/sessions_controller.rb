class Api::V1::SessionsController < Devise::SessionsController
  def create
    super do
      resposne = EmployeeSerializer.new(current_employee).serializable_hash
      render json: resposne and return
    end
  end
  include ActionController::MimeResponds

  respond_to :json
end
