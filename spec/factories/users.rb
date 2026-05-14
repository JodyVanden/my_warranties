FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    name { Faker::Name.name }
    password { "password123" }
    password_confirmation { "password123" }
    household
    
    trait :admin do
      # Can be used for future admin functionality
    end
    
    trait :with_inviter do
      association :invited_by, factory: :user
    end
  end
end
