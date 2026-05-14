class WarrantyReminderJob < ApplicationJob
  queue_as :default

  def perform
    # Process each household
    Household.find_each do |household|
      send_reminders_for_household(household)
    end
  end

  private

  def send_reminders_for_household(household)
    reminder_thresholds = household.reminder_thresholds || [30, 7, 1]
    
    reminder_thresholds.each do |days_before_expiry|
      target_date = Date.today + days_before_expiry.days
      
      # Find items expiring on the target date that haven't been reminded yet
      items_to_remind = household.items.active
        .where(warranty_expires_on: target_date)
        .includes(:warranty_notifications)
      
      items_to_remind.each do |item|
        # Get all users in the household
        household.users.each do |user|
          # Check if we already sent this reminder
          already_sent = user.warranty_notifications.exists?(
            item_id: item.id,
            days_before_expiry: days_before_expiry
          )
          
          next if already_sent
          
          # Send email notification
          WarrantyMailer.expiry_reminder(user, item, days_before_expiry).deliver_later
          
          # Record that we sent this notification
          user.warranty_notifications.create!(
            item: item,
            days_before_expiry: days_before_expiry,
            sent_at: Time.current
          )
        end
      end
    end
  end
end
