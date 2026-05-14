class WarrantyNotification < ApplicationRecord
  belongs_to :item
  belongs_to :user

  validates :days_before_expiry, presence: true, numericality: { greater_than: 0 }
  validates :sent_at, presence: true
  validates :item_id, uniqueness: { scope: [:user_id, :days_before_expiry], 
                                     message: "notification already sent for this threshold" }

  scope :recent, -> { order(sent_at: :desc) }
  scope :for_item, ->(item) { where(item: item) }
  scope :for_user, ->(user) { where(user: user) }
end
