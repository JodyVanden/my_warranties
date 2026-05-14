FactoryBot.define do
  factory :household do
    sequence(:name) { |n| "#{Faker::Team.name} #{n}" }
    
    after(:build) do |household|
      household.regenerate_invite_token! if household.invite_token.blank? && household.persisted?
    end
    
    after(:create) do |household|
      household.regenerate_invite_token! if household.invite_token.blank?
    end
    
    trait :with_expired_invite do
      after(:create) do |household|
        household.update_column(:invite_token_expires_at, 8.days.ago)
      end
    end
    
    trait :with_users do
      transient do
        user_count { 2 }
      end
      
      after(:create) do |household, evaluator|
        create_list(:user, evaluator.user_count, household: household)
      end
    end
  end
end
