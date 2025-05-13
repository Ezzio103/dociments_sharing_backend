module Api
  module V1
    class DocumentsController < ApplicationController
      skip_before_action :authorize_request, only: [:index, :show, :download]
      before_action :set_document, only: [:show, :update, :destroy, :download]
      
      # GET /api/v1/documents
      def index
        @documents = Document.all
        
        # Áp dụng các bộ lọc
        @documents = @documents.filter_by_keyword(params[:keyword])
        @documents = @documents.filter_by_category(params[:category])
        @documents = @documents.filter_by_document_type(params[:type])
        @documents = @documents.filter_by_year(params[:year])
        
        # Phân trang
        @documents = @documents.page(params[:page] || 1).per(params[:per_page] || 20)
        
        render json: {
          documents: @documents.as_json(
            except: [:user_id],
            include: [
              { user: { only: [:id, :username] } },
              { categories: { only: [:id, :name] } },
              { tags: { only: [:id, :name] } }
            ],
            methods: [:download_url]
          ),
          meta: {
            total_pages: @documents.total_pages,
            current_page: @documents.current_page,
            total_count: @documents.total_count
          }
        }
      end
      
      # GET /api/v1/documents/:id
      def show
        # Tăng lượt xem
        @document.increment!(:views_count)
        
        render json: @document.as_json(
          except: [:user_id],
          include: [
            { user: { only: [:id, :username] } },
            { categories: { only: [:id, :name] } },
            { tags: { only: [:id, :name] } }
          ],
          methods: [:download_url, :share_link]
        )
      end
      
      # POST /api/v1/documents
      def create
        @document = current_user.documents.new(document_params)
        
        if @document.save
          # Xử lý các categories
          if params[:category_ids].present?
            params[:category_ids].each do |category_id|
              @document.document_categories.create(category_id: category_id)
            end
          end
          
          # Xử lý các tags
          if params[:tag_names].present?
            params[:tag_names].each do |tag_name|
              tag = Tag.find_or_create_by(name: tag_name)
              @document.taggings.create(tag_id: tag.id)
            end
          end
          
          render json: @document.as_json(methods: [:download_url]), status: :created
        else
          render json: { errors: @document.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # PUT/PATCH /api/v1/documents/:id
      def update
        if @document.user_id != current_user.id && !current_user.admin?
          return render json: { error: 'Unauthorized' }, status: :forbidden
        end
        
        if @document.update(document_params)
          # Cập nhật categories nếu cần
          if params[:category_ids].present?
            @document.document_categories.destroy_all
            params[:category_ids].each do |category_id|
              @document.document_categories.create(category_id: category_id)
            end
          end
          
          # Cập nhật tags nếu cần
          if params[:tag_names].present?
            @document.taggings.destroy_all
            params[:tag_names].each do |tag_name|
              tag = Tag.find_or_create_by(name: tag_name)
              @document.taggings.create(tag_id: tag.id)
            end
          end
          
          render json: @document
        else
          render json: { errors: @document.errors.full_messages }, status: :unprocessable_entity
        end
      end
      
      # DELETE /api/v1/documents/:id
      def destroy
        if @document.user_id != current_user.id && !current_user.admin?
          return render json: { error: 'Unauthorized' }, status: :forbidden
        end
        
        @document.destroy
        head :no_content
      end
      
      # GET /api/v1/documents/:id/download
      def download
        # Tăng lượt tải xuống
        @document.increment!(:downloads_count)
        
        if @document.file.attached?
          redirect_to rails_blob_url(@document.file)
        else
          render json: { error: 'File not found' }, status: :not_found
        end
      end
      
      private
      
      def set_document
        @document = Document.find(params[:id])
      end
      
      def document_params
        params.permit(:title, :description, :document_type, :year, :file)
      end
    end
  end
end