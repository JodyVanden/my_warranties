require 'rails_helper'

RSpec.describe Item, type: :model do
  describe 'associations' do
    it { should belong_to(:household) }
    it { should have_many(:warranty_notifications).dependent(:destroy) }
    it { should have_one_attached(:receipt) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:purchase_date) }
    
    it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0).allow_nil }
    it { should validate_numericality_of(:warranty_duration_months).is_greater_than(0).allow_nil }
    
    it 'validates category is in CATEGORIES list' do
      item = build(:item, category: 'InvalidCategory')
      expect(item).not_to be_valid
      expect(item.errors[:category]).to include('is not included in the list')
    end
    
    it 'allows valid categories' do
      Item::CATEGORIES.each do |category|
        item = build(:item, category: category)
        expect(item).to be_valid
      end
    end
    
    it 'allows blank category' do
      item = build(:item, category: nil)
      expect(item).to be_valid
    end
  end

  describe 'receipt validation' do
    it 'accepts valid image formats' do
      item = create(:item)
      ['image/png', 'image/jpg', 'image/jpeg', 'image/gif'].each do |content_type|
        item.receipt.attach(io: StringIO.new('fake'), filename: 'receipt.jpg', content_type: content_type)
        expect(item).to be_valid
      end
    end

    it 'accepts PDF format' do
      item = create(:item, :with_receipt)
      expect(item).to be_valid
    end
  end

  describe 'scopes' do
    let(:household) { create(:household) }
    let!(:active_item) { create(:item, household: household, is_archived: false) }
    let!(:archived_item) { create(:item, household: household, is_archived: true) }

    describe '.active' do
      it 'returns only non-archived items' do
        expect(Item.active).to include(active_item)
        expect(Item.active).not_to include(archived_item)
      end
    end

    describe '.archived' do
      it 'returns only archived items' do
        expect(Item.archived).to include(archived_item)
        expect(Item.archived).not_to include(active_item)
      end
    end

    describe '.by_category' do
      let!(:electronics) { create(:item, household: household, category: 'Electronics') }
      let!(:appliance) { create(:item, household: household, category: 'Appliances') }

      it 'filters by category' do
        results = Item.by_category('Electronics')
        expect(results).to include(electronics)
        expect(results).not_to include(appliance)
      end

      it 'returns all items when category is blank' do
        expect(Item.by_category(nil).count).to eq(Item.count)
      end
    end

    describe '.expiring_soon' do
      let!(:expiring) { create(:item, household: household, warranty_expires_on: 15.days.from_now) }
      let!(:not_expiring) { create(:item, household: household, warranty_expires_on: 60.days.from_now) }

      it 'returns items expiring within specified days' do
        results = Item.expiring_soon(30)
        expect(results).to include(expiring)
        expect(results).not_to include(not_expiring)
      end
    end

    describe '.expired' do
      let!(:expired) { create(:item, household: household, warranty_expires_on: 10.days.ago) }
      let!(:valid) { create(:item, household: household, warranty_expires_on: 10.days.from_now) }

      it 'returns only expired items' do
        results = Item.expired
        expect(results).to include(expired)
        expect(results).not_to include(valid)
      end
    end

    describe '.search' do
      let!(:laptop) { create(:item, household: household, name: 'MacBook Pro', manufacturer: 'Apple') }
      let!(:phone) { create(:item, household: household, name: 'iPhone', serial_number: 'ABC123') }
      let!(:tv) { create(:item, household: household, name: 'Smart TV', store: 'Best Buy') }

      it 'searches by name' do
        expect(Item.search('MacBook')).to include(laptop)
      end

      it 'searches by manufacturer' do
        expect(Item.search('Apple')).to include(laptop)
      end

      it 'searches by serial number' do
        expect(Item.search('ABC123')).to include(phone)
      end

      it 'searches by store' do
        expect(Item.search('Best Buy')).to include(tv)
      end

      it 'is case insensitive' do
        expect(Item.search('macbook')).to include(laptop)
      end

      it 'returns all items when query is blank' do
        expect(Item.search('').count).to eq(Item.count)
      end
    end
  end

  describe '#calculate_warranty_expiration' do
    context 'when purchase_date and warranty_duration_months are present' do
      it 'calculates warranty_expires_on before validation' do
        item = build(:item, 
                    purchase_date: Date.new(2024, 1, 1),
                    warranty_duration_months: 12,
                    warranty_expires_on: nil)
        item.valid?
        expect(item.warranty_expires_on).to eq(Date.new(2025, 1, 1))
      end

      it 'handles leap years correctly' do
        item = build(:item,
                    purchase_date: Date.new(2024, 2, 29),
                    warranty_duration_months: 12,
                    warranty_expires_on: nil)
        item.valid?
        expect(item.warranty_expires_on).to eq(Date.new(2025, 2, 28))
      end
    end

    context 'when warranty_expires_on is already set' do
      it 'does not recalculate' do
        custom_date = Date.new(2025, 6, 15)
        item = build(:item,
                    purchase_date: Date.new(2024, 1, 1),
                    warranty_duration_months: 12,
                    warranty_expires_on: custom_date)
        item.valid?
        expect(item.warranty_expires_on).to eq(custom_date)
      end
    end

    context 'when warranty_duration_months is not present' do
      it 'does not calculate warranty_expires_on' do
        item = build(:item, :no_warranty)
        item.valid?
        expect(item.warranty_expires_on).to be_nil
      end
    end
  end

  describe 'default values' do
    let(:item) { create(:item) }

    it 'sets is_archived to false by default' do
      expect(item.is_archived).to be false
    end
  end
end
