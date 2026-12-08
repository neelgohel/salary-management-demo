class ApplicationController < ActionController::API
  def render_success(data, message = nil, status = :ok, meta: nil)
    serializer_option = data.is_a?(ActiveRecord::Relation) ? :each_serializer : :serializer
    serialized_data = ActiveModelSerializers::SerializableResource.new(data, serializer_option => serializer_for(data)).as_json
    response = { message: message, data: serialized_data }
    response[:meta] = meta unless meta.nil?
    render json: response, status: status
  end

  def render_error(message, status = :unprocessable_entity)
    render json: { message: message }, status: status
  end


  private

  def serializer_for(data)
    model_class = data.is_a?(ActiveRecord::Relation) ? data.klass : data.class
    "#{model_class.name}Serializer".constantize
  end
end
