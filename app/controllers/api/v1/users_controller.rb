module Api
  module V1
    class UsersController < ApplicationController
      skip_before_action :authorize_request, only: [:create, :login]
      
      # POST /api/v1/users
      def create
        @user = User.new(user_params)
        
        if @user.save
          token = @user.generate_jwt
          render json: { user: @user.as_json(except: :password_digest), token: token }, status: :created
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # POST /api/v1/users/login
      def login
        @user = User.find_by(email: params[:email])
        
        if @user&.authenticate(params[:password])
          token = @user.generate_jwt
          render json: { user: @user.as_json(except: :password_digest), token: token }
        else
          render json: { error: 'Invalid email or password' }, status: :unauthorized
        end
      end
      
      # GET /api/v1/users/me
      def me
        render json: current_user.as_json(except: :password_digest)
      end
      
      private
      
      def user_params
        params.permit(:username, :email, :password, :password_confirmation)
      end
    end
  end
end