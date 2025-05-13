module Api
  module V1
    class TagsController < ApplicationController
      skip_before_action :authorize_request, only: [:index, :show]
      before_action :set_tag, only: [:show, :update, :destroy]
      before_action :authorize_admin, only: [:update, :destroy]
      
      # GET /api/v1/tags
      def index
        @tags = Tag.all.order(:name)
        render json: @tags
      end
      
      # GET /api/v1/tags/:id
      def show
        render json: @tag.as_json(
          include: [
            { documents: { only: [:id, :title] } },
            { questions: { only: [:id, :title] } }
          ]
        )
      end
      
      # POST /api/v1/tags
      def create
        @tag = Tag.new(tag_params)
        
        if @tag.save
          render json: @tag, status: :created
        else
          render json: { errors: @tag.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # PUT/PATCH /api/v1/tags/:id
      def update
        if @tag.update(tag_params)
          render json: @tag
        else
          render json: { errors: @tag.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # DELETE /api/v1/tags/:id
      def destroy
        @tag.destroy
        head :no_content
      end
      
      private
      
      def set_tag
        @tag = Tag.find(params[:id])
      end
      
      def tag_params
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