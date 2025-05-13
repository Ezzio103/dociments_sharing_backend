# app/models/tag.rb
class Tag < ApplicationRecord
  has_many :taggings, dependent: :destroy
  has_many :questions, through: :taggings, source: :taggable, source_type: 'Question'
  has_many :documents, through: :taggings, source: :taggable, source_type: 'Document'
  
  validates :name, presence: true, uniqueness: true
end