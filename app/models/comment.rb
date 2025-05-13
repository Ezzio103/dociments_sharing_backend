class Comment < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :commentable, polymorphic: true
  belongs_to :parent, class_name: 'Comment', optional: true
  has_many :replies, class_name: 'Comment', foreign_key: :parent_id, dependent: :destroy
  
  # Validations
  validates :content, presence: true
  
  # Scopes
  scope :root_comments, -> { where(parent_id: nil) }
  scope :newest_first, -> { order(created_at: :desc) }
  
  # Instance methods
  def root?
    parent_id.nil?
  end
end