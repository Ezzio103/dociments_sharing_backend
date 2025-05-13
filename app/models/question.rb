class Question < ApplicationRecord
  # Associations
  belongs_to :user
  has_many :answers, dependent: :destroy
  has_many :comments, as: :commentable, dependent: :destroy
  has_many :taggings, as: :taggable, dependent: :destroy
  has_many :tags, through: :taggings
  
  # Validations
  validates :title, presence: true
  validates :content, presence: true
  
  # Scopes
  scope :filter_by_keyword, ->(keyword) { where("title ILIKE ? OR content ILIKE ?", "%#{keyword}%", "%#{keyword}%") if keyword.present? }
  scope :filter_by_tag, ->(tag_id) { joins(:tags).where(tags: { id: tag_id }) if tag_id.present? }
  scope :most_viewed, -> { order(views_count: :desc) }
  scope :most_answered, -> { left_joins(:answers).group(:id).order('COUNT(answers.id) DESC') }
  scope :unanswered, -> { left_joins(:answers).where(answers: { id: nil }) }
  
  # Instance methods
  def view_count
    self.views_count ||= 0
  end
  
  def increment_view_count!
    update(views_count: view_count + 1)
  end
  
  def best_answer
    answers.find_by(is_best: true)
  end
end