class Item < ApplicationRecord
  belongs_to :household
  has_one_attached :receipt
  has_many :warranty_notifications, dependent: :destroy

  # Categories
  CATEGORIES = [
    "Electronics",
    "Appliances",
    "Tools",
    "Furniture",
    "Automotive",
    "Home & Garden",
    "Sports & Outdoors",
    "Other"
  ].freeze

  # Validations
  validates :name, presence: true
  validates :purchase_date, presence: true
  validates :category, inclusion: { in: CATEGORIES, allow_blank: true }
  validates :price, numericality: { greater_than_or_equal_to: 0, allow_blank: true }
  validates :warranty_duration_months, numericality: { greater_than: 0, allow_blank: true }
  
  # Receipt validation
  validate :acceptable_receipt, if: -> { receipt.attached? }

  # Scopes
  scope :active, -> { where(is_archived: false) }
  scope :archived, -> { where(is_archived: true) }
  scope :by_category, ->(category) { where(category: category) if category.present? }
  scope :expiring_soon, ->(days = 30) { 
    active.where('warranty_expires_on BETWEEN ? AND ?', Date.today, Date.today + days.days)
  }
  scope :expired, -> { active.where('warranty_expires_on < ?', Date.today) }
  scope :search, ->(query) {
    return all if query.blank?
    where('name ILIKE ? OR manufacturer ILIKE ? OR serial_number ILIKE ? OR store ILIKE ?',
          "%#{query}%", "%#{query}%", "%#{query}%", "%#{query}%")
  }

  # Callbacks
  before_validation :calculate_warranty_expiration, if: :should_calculate_expiration?

  private

  def should_calculate_expiration?
    purchase_date.present? && warranty_duration_months.present? && warranty_expires_on.blank?
  end

  def calculate_warranty_expiration
    self.warranty_expires_on = purchase_date + warranty_duration_months.months
  end

  def acceptable_receipt
    acceptable_types = ['image/png', 'image/jpg', 'image/jpeg', 'image/gif', 'application/pdf']
    
    unless receipt.content_type.in?(acceptable_types)
      errors.add(:receipt, 'must be a PNG, JPG, GIF, or PDF')
    end
    
    if receipt.byte_size > 10.megabytes
      errors.add(:receipt, 'must be less than 10MB')
    end
  end
end
