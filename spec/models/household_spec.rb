require 'rails_helper'

RSpec.describe Household, type: :model do
  describe 'associations' do
    it { should have_many(:users).dependent(:destroy) }
    it { should have_many(:items).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
  end

  describe 'invite token generation' do
    let(:household) { build(:household) }

    it 'generates an invite token on creation' do
      household.save
      expect(household.invite_token).to be_present
      expect(household.invite_token.length).to be >= 32
    end

    it 'sets invite token expiration to 7 days from now' do
      Timecop.freeze(Time.current) do
        household.save
        expect(household.invite_token_expires_at).to be_within(1.second).of(7.days.from_now)
      end
    end

    it 'does not overwrite existing invite token' do
      household.save
      original_token = household.invite_token
      household.update(name: 'Updated Name')
      expect(household.invite_token).to eq(original_token)
    end
  end

  describe '#regenerate_invite_token!' do
    let(:household) { create(:household) }

    it 'generates a new invite token' do
      original_token = household.invite_token
      household.regenerate_invite_token!
      expect(household.invite_token).not_to eq(original_token)
    end

    it 'extends the expiration date' do
      household.update(invite_token_expires_at: 1.day.from_now)
      Timecop.freeze(Time.current) do
        household.regenerate_invite_token!
        expect(household.invite_token_expires_at).to be_within(1.second).of(7.days.from_now)
      end
    end
  end

  describe '#invite_token_valid?' do
    context 'when invite token has not expired' do
      let(:household) { create(:household) }

      it 'returns true' do
        expect(household.invite_token_valid?).to be true
      end
    end

    context 'when invite token has expired' do
      let(:household) { create(:household, :with_expired_invite) }

      it 'returns false' do
        expect(household.invite_token_valid?).to be false
      end
    end
  end

  describe '#invite_url' do
    let(:household) { create(:household) }

    it 'returns a URL with the invite token' do
      expect(household.invite_url).to include(household.invite_token)
      expect(household.invite_url).to include('/invitations/')
    end
  end

  describe 'default reminder_thresholds' do
    let(:household) { create(:household) }

    it 'sets default reminder thresholds to [30, 7, 1]' do
      expect(household.reminder_thresholds).to eq([30, 7, 1])
    end

    it 'allows custom reminder thresholds' do
      household.update(reminder_thresholds: [60, 30, 14, 7])
      expect(household.reminder_thresholds).to eq([60, 30, 14, 7])
    end
  end
end
