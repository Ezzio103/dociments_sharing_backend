class Document < ApplicationRecord
  # Associations
  belongs_to :user
  has_many :document_categories, dependent: :destroy
  has_many :categories, through: :document_categories
  has_many :comments, as: :commentable, dependent: :destroy
  has_many :taggings, as: :taggable, dependent: :destroy
  has_many :tags, through: :taggings
  
  # Active Storage
  has_one_attached :file
  
  # Validations
  validates :title, presence: true
  validates :file, attached: true, 
    content_type: ['application/pdf', 'application/msword', 
                  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
                  'application/vnd.ms-excel',
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                  'application/vnd.ms-powerpoint',
                  'application/vnd.openxmlformats-officedocument.presentationml.presentation',
                  'text/plain', 'image/jpeg', 'image/png']
                  
  # Scopes
  scope :filter_by_keyword, ->(keyword) { where("title ILIKE ? OR description ILIKE ?", "%#{keyword}%", "%#{keyword}%") if keyword.present? }
  scope :filter_by_category, ->(category_id) { joins(:categories).where(categories: { id: category_id }) if category_id.present? }
  scope :filter_by_document_type, ->(type) { where(document_type: type) if type.present? }
  scope :filter_by_year, ->(year) { where(year: year) if year.present? }
  
  # Instance methods
  def download_url
    Rails.application.routes.url_helpers.rails_blob_url(file, only_path: false) if file.attached?
  end
  
  def share_link
    "#{Rails.application.config.action_mailer.default_url_options[:host]}/documents/#{id}"
  end
end