class ApplicationController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods
  
  before_action :authorize_request
  
  # Xử lý các ngoại lệ
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from JWT::DecodeError, with: :unauthorized
  
  private
  
  def authorize_request
    header = request.headers['Authorization']
    header = header.split(' ').last if header
    
    begin
      @decoded = JWT.decode(header, Rails.application.credentials.secret_key_base)
      @current_user = User.find(@decoded[0]['id'])
    rescue JWT::DecodeError => e
      render json: { errors: e.message }, status: :unauthorized
    rescue ActiveRecord::RecordNotFound => e
      render json: { errors: e.message }, status: :unauthorized
    end
  end
  
  def current_user
    @current_user
  end
  
  def not_found(error)
    render json: { error: error.message }, status: :not_found
  end
  
  def unprocessable_entity(error)
    render json: { errors: error.record.errors.full_messages }, status: :unprocessable_entity
  end
  
  def unauthorized(error)
    render json: { error: error.message }, status: :unauthorized
  end
end