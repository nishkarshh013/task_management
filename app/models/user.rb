class User < ApplicationRecord
  has_secure_password

  has_many :tasks, dependent: :destroy

  enum :role, { admin: 0, user: 1}

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email address" }

  validates :password, length: { minimum: 6 }, if: -> { password.present? }
end
