module Api
  module V1
    class AnswersController < ApplicationController
      before_action :set_question, only: [ :index, :create ]  # Chỉ áp dụng cho các actions cần question_id
      before_action :set_answer, only: [ :show, :update, :destroy, :mark_as_best ]
      before_action :set_question_from_answer, only: [ :mark_as_best ]  # Thêm để lấy question khi cần cho mark_as_best

      # GET /api/v1/questions/:question_id/answers
      def index
        @answers = @question.answers

        # Sắp xếp
        case params[:sort_by]
        when "best_first"
          @answers = @answers.best_first.newest_first
        when "newest"
          @answers = @answers.newest_first
        else
          @answers = @answers.best_first.newest_first # mặc định
        end

        render json: @answers.as_json(
          except: [ :user_id, :question_id ],
          include: { user: { only: [ :id, :username ] } }
        )
      end

      # GET /api/v1/answers/:id
      def show
        render json: @answer.as_json(
          except: [ :user_id, :question_id ],
          include: { user: { only: [ :id, :username ] } }
        )
      end

      # POST /api/v1/questions/:question_id/answers
      def create
        @answer = @question.answers.new(answer_params)
        @answer.user = current_user

        if @answer.save
          render json: @answer, status: :created
        else
          render json: { errors: @answer.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT/PATCH /api/v1/answers/:id
      def update
        if @answer.user_id != current_user.id && !current_user.admin?
          return render json: { error: "Unauthorized" }, status: :forbidden
        end

        if @answer.update(answer_params)
          render json: @answer
        else
          render json: { errors: @answer.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/answers/:id
      def destroy
        if @answer.user_id != current_user.id && !current_user.admin?
          return render json: { error: "Unauthorized" }, status: :forbidden
        end

        @answer.destroy
        head :no_content
      end

      # POST /api/v1/answers/:id/mark_as_best
      def mark_as_best
        # Chỉ người đặt câu hỏi mới có thể đánh dấu câu trả lời là tốt nhất
        if @question.user_id != current_user.id
          return render json: { error: "Unauthorized" }, status: :forbidden
        end

        @answer.update(is_best: true)
        render json: @answer
      end

      private

      def set_question
        @question = Question.find(params[:question_id]) if params[:question_id].present?
      end

      def set_answer
        @answer = if params[:question_id].present?
                    Question.find(params[:question_id]).answers.find(params[:id])
        else
                    Answer.find(params[:id])
        end
      end

      def set_question_from_answer
        @question = @answer.question
      end

      def answer_params
        params.permit(:content)
      end
    end
  end
end
