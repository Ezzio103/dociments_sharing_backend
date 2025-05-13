# app/models/category.rb
class Category < ApplicationRecord
  has_many :document_categories, dependent: :destroy
  has_many :documents, through: :document_categories
  
  validates :name, presence: true, uniqueness: true
end