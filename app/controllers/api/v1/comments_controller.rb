module Api
  module V1
    class CommentsController < ApplicationController
      before_action :set_commentable, only: [:index, :create]
      before_action :set_comment, only: [:show, :update, :destroy]
      
      # GET /api/v1/comments/:commentable_type/:commentable_id
      def index
        @comments = @commentable.comments.root_comments.newest_first
        
        # Phân trang
        @comments = @comments.page(params[:page] || 1).per(params[:per_page] || 10)
        
        render json: {
          comments: @comments.as_json(
            except: [:user_id, :commentable_id, :commentable_type],
            include: [
              { user: { only: [:id, :username] } },
              { 
                replies: { 
                  except: [:user_id, :commentable_id, :commentable_type],
                  include: { user: { only: [:id, :username] } }
                }
              }
            ]
          ),
          meta: {
            total_pages: @comments.total_pages,
            current_page: @comments.current_page,
            total_count: @comments.total_count
          }
        }
      end
      
      # GET /api/v1/comments/:id
      def show
        render json: @comment.as_json(
          except: [:user_id, :commentable_id, :commentable_type],
          include: [
            { user: { only: [:id, :username] } },
            { 
              replies: { 
                except: [:user_id, :commentable_id, :commentable_type],
                include: { user: { only: [:id, :username] } }
              }
            }
          ]
        )
      end
      
      # POST /api/v1/comments
      def create
        @comment = @commentable.comments.new(comment_params)
        @comment.user = current_user
        
        if @comment.save
          render json: @comment, status: :created
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # POST /api/v1/comments/:id/reply
      def reply
        parent_comment = Comment.find(params[:id])
        @comment = parent_comment.commentable.comments.new(comment_params)
        @comment.user = current_user
        @comment.parent_id = parent_comment.id
        
        if @comment.save
          render json: @comment, status: :created
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # PUT/PATCH /api/v1/comments/:id
      def update
        if @comment.user_id != current_user.id && !current_user.admin?
          return render json: { error: 'Unauthorized' }, status: :forbidden
        end
        
        if @comment.update(comment_params)
          render json: @comment
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # DELETE /api/v1/comments/:id
      def destroy
        if @comment.user_id != current_user.id && !current_user.admin?
          return render json: { error: 'Unauthorized' }, status: :forbidden
        end
        
        @comment.destroy
        head :no_content
      end
      
      private
      
      def set_commentable
        if params[:commentable_type] && params[:commentable_id]
          @commentable_type = params[:commentable_type].classify
          @commentable_id = params[:commentable_id]
          
          # Kiểm tra commentable_type hợp lệ (phòng tránh các lỗ hổng bảo mật)
          unless ['Document', 'Question', 'Answer'].include?(@commentable_type)
            return render json: { error: 'Invalid commentable type' }, status: :bad_request
          end
          
          @commentable = @commentable_type.constantize.find(@commentable_id)
        end
      end
      
      def set_comment
        @comment = Comment.find(params[:id])
      end
      
      def comment_params
        params.permit(:content, :parent_id)
      end
    end
  end
end