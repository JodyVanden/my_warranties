require "rails_helper"

RSpec.describe WarrantyMailer, type: :mailer do
  describe "expiry_reminder" do
    let(:household) { create(:household) }
    let(:user) { create(:user, household: household) }
    let(:item) { create(:item, household: household, name: "Test Item") }
    let(:days_before_expiry) { 7 }
    let(:mail) { WarrantyMailer.expiry_reminder(user, item, days_before_expiry) }

    it "renders the headers" do
      expect(mail.subject).to eq("⚠️ Warranty Alert: Test Item expires in 7 days")
      expect(mail.to).to eq([user.email_address])
      expect(mail.from).to eq(["notifications@mywarranties.app"])
    end

    it "renders the body" do
      expect(mail.body.encoded).to match(user.name)
      expect(mail.body.encoded).to match("Test Item")
      expect(mail.body.encoded).to match("7 days")
    end
  end
end
