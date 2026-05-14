require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it { should have_many(:sessions).dependent(:destroy) }
    it { should have_many(:warranty_notifications).dependent(:destroy) }
    it { should belong_to(:household) }
    it { should belong_to(:invited_by).class_name('User').optional }
  end

  describe 'validations' do
    subject { build(:user) }
    
    it { should validate_presence_of(:email_address) }
    it { should validate_uniqueness_of(:email_address).ignoring_case_sensitivity }
    it { should validate_presence_of(:name) }
    it { should have_secure_password }
  end

  describe 'email normalization' do
    it 'normalizes email to lowercase' do
      user = create(:user, email_address: 'TEST@EXAMPLE.COM')
      expect(user.email_address).to eq('test@example.com')
    end

    it 'strips whitespace from email' do
      user = create(:user, email_address: '  test@example.com  ')
      expect(user.email_address).to eq('test@example.com')
    end
  end

  describe 'household membership' do
    let(:household) { create(:household) }
    let(:user) { create(:user, household: household) }

    it 'belongs to a household' do
      expect(user.household).to eq(household)
    end
  end

  describe 'invitation tracking' do
    let(:inviter) { create(:user) }
    let(:invitee) { create(:user, :with_inviter, invited_by: inviter) }

    it 'tracks who invited the user' do
      expect(invitee.invited_by).to eq(inviter)
    end
  end
end
