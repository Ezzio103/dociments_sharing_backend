module Api
  module V1
    class CategoriesController < ApplicationController
      skip_before_action :authorize_request, only: [:index, :show]
      before_action :set_category, only: [:show, :update, :destroy]
      before_action :authorize_admin, only: [:create, :update, :destroy]
      
      # GET /api/v1/categories
      def index
        @categories = Category.all.order(:name)
        render json: @categories
      end
      
      # GET /api/v1/categories/:id
      def show
        render json: @category.as_json(
          include: { documents: { only: [:id, :title] } }
        )
      end
      
      # POST /api/v1/categories
      def create
        @category = Category.new(category_params)
        
        if @category.save
          render json: @category, status: :created
        else
          render json: { errors: @category.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # PUT/PATCH /api/v1/categories/:id
      def update
        if @category.update(category_params)
          render json: @category
        else
          render json: { errors: @category.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # DELETE /api/v1/categories/:id
      def destroy
        @category.destroy
        head :no_content
      end
      
      private
      
      def set_category
        @category = Category.find(params[:id])
      end
      
      def category_params
        params.permit(:name)
      end
      
      def authorize_admin
        unless current_user.admin?
          render json: { error: 'Unauthorized. Admin access required.' }, status: :forbidden
        end
      end
    end
  end
end