# Preview all emails at http://localhost:3000/rails/mailers/warranty_mailer
class WarrantyMailerPreview < ActionMailer::Preview

  # Preview this email at http://localhost:3000/rails/mailers/warranty_mailer/expiry_reminder
  def expiry_reminder
    WarrantyMailer.expiry_reminder
  end

end
