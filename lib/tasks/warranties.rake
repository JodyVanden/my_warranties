namespace :warranties do
  desc "Send warranty expiry reminder emails"
  task send_reminders: :environment do
    puts "Starting warranty reminder job at #{Time.current}"
    
    WarrantyReminderJob.perform_now
    
    puts "Warranty reminder job completed at #{Time.current}"
  end
end
