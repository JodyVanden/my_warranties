class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :warranty_notifications, dependent: :destroy

  belongs_to :household
  belongs_to :invited_by, class_name: "User", foreign_key: "invited_by_user_id", optional: true

  validates :email_address, presence: true, uniqueness: true
  validates :name, presence: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }
end
