class User < ApplicationRecord
  has_secure_password
  
  # Associations
  has_many :documents, dependent: :destroy
  has_many :questions, dependent: :destroy
  has_many :answers, dependent: :destroy
  has_many :comments, dependent: :destroy
  
  # Validations
  validates :username, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }, if: :password_digest_changed?
  
  # Enums
 enum :role, { user: 'user', admin: 'admin' }, default: 'user'
  
  
  # Methods
  def generate_jwt
    JWT.encode(
      { 
        id: id,
        username: username,
        exp: 24.hours.from_now.to_i
      },
      Rails.application.credentials.secret_key_base
    )
  end
end