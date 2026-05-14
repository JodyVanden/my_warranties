FactoryBot.define do
  factory :warranty_notification do
    item
    user
    days_before_expiry { [1, 7, 30].sample }
    sent_at { Time.current }
  end
end
