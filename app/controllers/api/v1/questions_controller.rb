module Api
  module V1
    class QuestionsController < ApplicationController
      skip_before_action :authorize_request, only: [:index, :show]
      before_action :set_question, only: [:show, :update, :destroy]
      
      # GET /api/v1/questions
      def index
        @questions = Question.all
        
        # Áp dụng các bộ lọc
        @questions = @questions.filter_by_keyword(params[:keyword]) if params[:keyword].present?
        @questions = @questions.filter_by_tag(params[:tag_id]) if params[:tag_id].present?
        
        # Sắp xếp
        case params[:sort_by]
        when 'newest'
          @questions = @questions.order(created_at: :desc)
        when 'most_viewed'
          @questions = @questions.most_viewed
        when 'most_answered'
          @questions = @questions.most_answered
        when 'unanswered'
          @questions = @questions.unanswered
        else
          @questions = @questions.order(created_at: :desc) # mặc định: mới nhất
        end
        
        # Phân trang
        @questions = @questions.page(params[:page] || 1).per(params[:per_page] || 20)
        
        render json: {
          questions: @questions.as_json(
            except: [:user_id],
            include: [
              { user: { only: [:id, :username] } },
              { tags: { only: [:id, :name] } }
            ],
            methods: [:view_count]
          ),
          meta: {
            total_pages: @questions.total_pages,
            current_page: @questions.current_page,
            total_count: @questions.total_count
          }
        }
      end
      
      # GET /api/v1/questions/:id
      def show
        # Tăng lượt xem
        @question.increment_view_count!
        
        # Lấy các câu trả lời theo sắp xếp
        @answers = @question.answers
        case params[:answers_sort_by]
        when 'best_first'
          @answers = @answers.best_first.newest_first
        when 'newest'
          @answers = @answers.newest_first
        else
          @answers = @answers.best_first.newest_first # mặc định
        end
        
        render json: @question.as_json(
          except: [:user_id],
          include: [
            { user: { only: [:id, :username] } },
            { tags: { only: [:id, :name] } },
            { 
              answers: { 
                except: [:user_id, :question_id],
                include: { user: { only: [:id, :username] } }
              }
            }
          ],
          methods: [:view_count]
        )
      end
      
      # POST /api/v1/questions
      def create
        @question = current_user.questions.new(question_params)
        
        if @question.save
          # Xử lý các tags
          if params[:tag_names].present?
            params[:tag_names].each do |tag_name|
              tag = Tag.find_or_create_by(name: tag_name)
              @question.taggings.create(tag_id: tag.id)
            end
          end
          
          render json: @question, status: :created
        else
          render json: { errors: @question.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # PUT/PATCH /api/v1/questions/:id
      def update
        if @question.user_id != current_user.id && !current_user.admin?
          return render json: { error: 'Unauthorized' }, status: :forbidden
        end
        
        if @question.update(question_params)
          # Cập nhật tags nếu cần
          if params[:tag_names].present?
            @question.taggings.destroy_all
            params[:tag_names].each do |tag_name|
              tag = Tag.find_or_create_by(name: tag_name)
              @question.taggings.create(tag_id: tag.id)
            end
          end
          
          render json: @question
        else
          render json: { errors: @question.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # DELETE /api/v1/questions/:id
      def destroy
        if @question.user_id != current_user.id && !current_user.admin?
          return render json: { error: 'Unauthorized' }, status: :forbidden
        end
        
        @question.destroy
        head :no_content
      end
      
      private
      
      def set_question
        @question = Question.find(params[:id])
      end
      
      def question_params
        params.permit(:title, :content)
      end
    end
  end
end