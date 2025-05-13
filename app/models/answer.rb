# app/models/answer.rb
class Answer < ApplicationRecord
  belongs_to :question
  belongs_to :user
  has_many :comments, as: :commentable, dependent: :destroy
  
  validates :content, presence: true
  
  scope :newest_first, -> { order(created_at: :desc) }
  scope :best_first, -> { order(is_best: :desc) }
  
  # Chỉ cho phép một câu trả lời được đánh dấu là tốt nhất
  after_save :ensure_only_one_best_answer, if: -> { saved_change_to_is_best? && is_best? }
  
  private
  
  def ensure_only_one_best_answer
    question.answers.where.not(id: id).update_all(is_best: false)
  end
end