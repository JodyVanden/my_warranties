class Household < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :items, dependent: :destroy

  accepts_nested_attributes_for :users

  validates :name, presence: true

  before_create :generate_invite_token

  def regenerate_invite_token!
    generate_invite_token
    save!
  end

  def invite_token_valid?
    invite_token_expires_at.present? && invite_token_expires_at > Time.current
  end

  def invite_url
    "/invitations/#{invite_token}"
  end

  private

  def generate_invite_token
    self.invite_token = SecureRandom.urlsafe_base64(32)
    self.invite_token_expires_at = 7.days.from_now
  end
end
