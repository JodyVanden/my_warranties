require 'rails_helper'

RSpec.describe WarrantyReminderJob, type: :job do
  describe '#perform' do
    let(:household) { create(:household, reminder_thresholds: [30, 7, 1]) }
    let!(:user) { create(:user, household: household) }

    context 'when items are expiring at reminder thresholds' do
      let!(:item_30_days) do
        create(:item, 
          household: household,
          warranty_expires_on: 30.days.from_now.to_date,
          is_archived: false
        )
      end
      
      let!(:item_7_days) do
        create(:item, 
          household: household,
          warranty_expires_on: 7.days.from_now.to_date,
          is_archived: false
        )
      end
      
      let!(:item_1_day) do
        create(:item, 
          household: household,
          warranty_expires_on: 1.day.from_now.to_date,
          is_archived: false
        )
      end

      it 'enqueues reminder emails for all threshold dates' do
        expect {
          WarrantyReminderJob.new.perform
        }.to have_enqueued_job(ActionMailer::MailDeliveryJob).exactly(3).times
      end

      it 'creates warranty notification records for each reminder' do
        expect {
          WarrantyReminderJob.new.perform
        }.to change(WarrantyNotification, :count).by(3)
      end

      it 'records correct days_before_expiry in notifications' do
        WarrantyReminderJob.new.perform

        expect(user.warranty_notifications.pluck(:days_before_expiry)).to contain_exactly(30, 7, 1)
      end

      it 'records the items correctly in notifications' do
        WarrantyReminderJob.new.perform

        notification_items = user.warranty_notifications.map(&:item)
        expect(notification_items).to contain_exactly(item_30_days, item_7_days, item_1_day)
      end
    end

    context 'when notification was already sent' do
      let!(:item) do
        create(:item, 
          household: household,
          warranty_expires_on: 7.days.from_now.to_date,
          is_archived: false
        )
      end

      let!(:existing_notification) do
        create(:warranty_notification,
          user: user,
          item: item,
          days_before_expiry: 7
        )
      end

      it 'does not send duplicate reminders' do
        expect {
          WarrantyReminderJob.new.perform
        }.not_to have_enqueued_job(ActionMailer::MailDeliveryJob)
      end

      it 'does not create duplicate notification records' do
        expect {
          WarrantyReminderJob.new.perform
        }.not_to change(WarrantyNotification, :count)
      end
    end

    context 'when items are archived' do
      let!(:archived_item) do
        create(:item, 
          household: household,
          warranty_expires_on: 7.days.from_now.to_date,
          is_archived: true
        )
      end

      it 'does not send reminders for archived items' do
        expect {
          WarrantyReminderJob.new.perform
        }.not_to have_enqueued_job(ActionMailer::MailDeliveryJob)
      end
    end

    context 'when household has multiple users' do
      let!(:user2) { create(:user, household: household) }
      let!(:user3) { create(:user, household: household) }
      
      let!(:item) do
        create(:item, 
          household: household,
          warranty_expires_on: 7.days.from_now.to_date,
          is_archived: false
        )
      end

      it 'sends reminders to all household users' do
        expect {
          WarrantyReminderJob.new.perform
        }.to have_enqueued_job(ActionMailer::MailDeliveryJob).exactly(3).times
      end

      it 'creates notifications for each user' do
        expect {
          WarrantyReminderJob.new.perform
        }.to change(WarrantyNotification, :count).by(3)

        expect(user.warranty_notifications.count).to eq(1)
        expect(user2.warranty_notifications.count).to eq(1)
        expect(user3.warranty_notifications.count).to eq(1)
      end

      it 'sends emails to correct recipients' do
        WarrantyReminderJob.new.perform
        
        # Perform the enqueued mailer jobs
        perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)
        
        expect(ActionMailer::Base.deliveries.count).to eq(3)
        expect(ActionMailer::Base.deliveries.map(&:to).flatten).to contain_exactly(
          user.email_address, user2.email_address, user3.email_address
        )
      end
    end

    context 'when household has custom reminder thresholds' do
      let(:custom_household) { create(:household, reminder_thresholds: [60, 14]) }
      let!(:custom_user) { create(:user, household: custom_household) }
      
      let!(:item_60_days) do
        create(:item, 
          household: custom_household,
          warranty_expires_on: 60.days.from_now.to_date,
          is_archived: false
        )
      end
      
      let!(:item_14_days) do
        create(:item, 
          household: custom_household,
          warranty_expires_on: 14.days.from_now.to_date,
          is_archived: false
        )
      end

      it 'uses custom thresholds for reminders' do
        expect {
          WarrantyReminderJob.new.perform
        }.to have_enqueued_job(ActionMailer::MailDeliveryJob).exactly(2).times
      end

      it 'records correct custom thresholds in notifications' do
        WarrantyReminderJob.new.perform

        expect(custom_user.warranty_notifications.pluck(:days_before_expiry)).to contain_exactly(60, 14)
      end
    end

    context 'when household has no reminder_thresholds set' do
      let(:household_nil_thresholds) { create(:household, reminder_thresholds: nil) }
      let!(:user_nil_thresholds) { create(:user, household: household_nil_thresholds) }
      
      let!(:item_30_days) do
        create(:item, 
          household: household_nil_thresholds,
          warranty_expires_on: 30.days.from_now.to_date,
          is_archived: false
        )
      end

      it 'uses default thresholds [30, 7, 1]' do
        expect {
          WarrantyReminderJob.new.perform
        }.to have_enqueued_job(ActionMailer::MailDeliveryJob).once
      end

      it 'records notification with 30 days threshold' do
        WarrantyReminderJob.new.perform

        expect(user_nil_thresholds.warranty_notifications.first.days_before_expiry).to eq(30)
      end
    end

    context 'when no items are expiring at threshold dates' do
      let!(:item_far_future) do
        create(:item, 
          household: household,
          warranty_expires_on: 90.days.from_now.to_date,
          is_archived: false
        )
      end

      it 'does not send any reminders' do
        expect {
          WarrantyReminderJob.new.perform
        }.not_to have_enqueued_job(ActionMailer::MailDeliveryJob)
      end
    end

    context 'when processing multiple households' do
      let(:household2) { create(:household, reminder_thresholds: [7]) }
      let!(:user2) { create(:user, household: household2) }
      
      let!(:item1) do
        create(:item, 
          household: household,
          warranty_expires_on: 7.days.from_now.to_date,
          is_archived: false
        )
      end
      
      let!(:item2) do
        create(:item, 
          household: household2,
          warranty_expires_on: 7.days.from_now.to_date,
          is_archived: false
        )
      end

      it 'sends reminders for all households' do
        expect {
          WarrantyReminderJob.new.perform
        }.to have_enqueued_job(ActionMailer::MailDeliveryJob).exactly(2).times
      end

      it 'creates notifications for users in different households' do
        expect {
          WarrantyReminderJob.new.perform
        }.to change(WarrantyNotification, :count).by(2)

        expect(user.warranty_notifications.count).to eq(1)
        expect(user2.warranty_notifications.count).to eq(1)
      end

      it 'associates notifications with correct items' do
        WarrantyReminderJob.new.perform

        expect(user.warranty_notifications.first.item).to eq(item1)
        expect(user2.warranty_notifications.first.item).to eq(item2)
      end
    end
  end
end
