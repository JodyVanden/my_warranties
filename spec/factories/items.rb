FactoryBot.define do
  factory :item do
    name { Faker::Device.model_name }
    category { Item::CATEGORIES.sample }
    manufacturer { Faker::Company.name }
    price { Faker::Commerce.price(range: 50.0..2000.0) }
    purchase_date { Faker::Date.between(from: 2.years.ago, to: Date.today) }
    warranty_duration_months { [6, 12, 24, 36].sample }
    store { Faker::Company.name }
    serial_number { Faker::Device.serial }
    is_archived { false }
    notes { Faker::Lorem.sentence }
    household
    
    # warranty_expires_on will be calculated by the model callback
    
    trait :with_receipt do
      after(:build) do |item|
        item.receipt.attach(
          io: File.open(Rails.root.join('spec', 'fixtures', 'files', 'sample_receipt.pdf')),
          filename: 'sample_receipt.pdf',
          content_type: 'application/pdf'
        )
      end
    end
    
    trait :archived do
      is_archived { true }
    end
    
    trait :active do
      warranty_expires_on { 6.months.from_now }
    end
    
    trait :expiring_soon do
      warranty_expires_on { 15.days.from_now }
    end
    
    trait :expired do
      warranty_expires_on { 10.days.ago }
    end
    
    trait :no_warranty do
      warranty_duration_months { nil }
      warranty_expires_on { nil }
    end
  end
end
