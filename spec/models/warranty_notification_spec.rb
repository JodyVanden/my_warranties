require 'rails_helper'

RSpec.describe WarrantyNotification, type: :model do
  describe 'associations' do
    it { should belong_to(:item) }
    it { should belong_to(:user) }
  end

  describe 'validations' do
    it { should validate_presence_of(:days_before_expiry) }
    it { should validate_presence_of(:sent_at) }
    it { should validate_numericality_of(:days_before_expiry).is_greater_than(0) }
    
    context 'uniqueness validation' do
      let(:household) { create(:household) }
      let(:user) { create(:user, household: household) }
      let(:item) { create(:item, household: household) }
      let!(:existing_notification) do
        create(:warranty_notification, 
               item: item, 
               user: user, 
               days_before_expiry: 7)
      end

      it 'prevents duplicate notifications for same item/user/threshold' do
        duplicate = build(:warranty_notification,
                         item: item,
                         user: user,
                         days_before_expiry: 7)
        expect(duplicate).not_to be_valid
        expect(duplicate.errors[:item_id]).to include('notification already sent for this threshold')
      end

      it 'allows notifications with different thresholds' do
        different = build(:warranty_notification,
                         item: item,
                         user: user,
                         days_before_expiry: 30)
        expect(different).to be_valid
      end
    end
  end

  describe 'scopes' do
    let(:household) { create(:household) }
    let(:user) { create(:user, household: household) }
    let(:item) { create(:item, household: household) }
    let!(:old_notification) { create(:warranty_notification, item: item, user: user, days_before_expiry: 7, sent_at: 5.days.ago) }
    let!(:recent_notification) { create(:warranty_notification, item: item, user: user, days_before_expiry: 30, sent_at: 1.day.ago) }

    describe '.recent' do
      it 'orders notifications by sent_at descending' do
        expect(WarrantyNotification.recent.first).to eq(recent_notification)
        expect(WarrantyNotification.recent.last).to eq(old_notification)
      end
    end

    describe '.for_item' do
      let(:other_item) { create(:item, household: household) }
      let!(:other_notification) { create(:warranty_notification, item: other_item, user: user) }

      it 'returns notifications for specific item' do
        results = WarrantyNotification.for_item(item)
        expect(results).to include(old_notification, recent_notification)
        expect(results).not_to include(other_notification)
      end
    end

    describe '.for_user' do
      let(:other_user) { create(:user, household: household) }
      let!(:other_notification) { create(:warranty_notification, item: item, user: other_user) }

      it 'returns notifications for specific user' do
        results = WarrantyNotification.for_user(user)
        expect(results).to include(old_notification, recent_notification)
        expect(results).not_to include(other_notification)
      end
    end
  end
end
