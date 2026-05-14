class WarrantyMailer < ApplicationMailer
  default from: 'notifications@mywarranties.app'

  def expiry_reminder(user, item, days_before_expiry)
    @user = user
    @item = item
    @days_before_expiry = days_before_expiry
    @household = user.household

    mail(
      to: user.email_address,
      subject: "⚠️ Warranty Alert: #{item.name} expires in #{days_before_expiry} #{days_before_expiry == 1 ? 'day' : 'days'}"
    )
  end
end
