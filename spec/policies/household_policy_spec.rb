require 'rails_helper'

RSpec.describe HouseholdPolicy, type: :policy do
  let(:household1) { create(:household) }
  let(:household2) { create(:household) }
  let(:user1) { create(:user, household: household1) }
  let(:user2) { create(:user, household: household2) }

  describe "#show?" do
    it "allows users to view their own household" do
      policy = HouseholdPolicy.new(user1, household1)
      expect(policy.show?).to be true
    end

    it "denies users from viewing other households" do
      policy = HouseholdPolicy.new(user1, household2)
      expect(policy.show?).to be false
    end

    it "denies guest users" do
      policy = HouseholdPolicy.new(nil, household1)
      expect(policy.show?).to be false
    end
  end

  describe "#update?" do
    it "allows users to update their own household" do
      policy = HouseholdPolicy.new(user1, household1)
      expect(policy.update?).to be true
    end

    it "denies users from updating other households" do
      policy = HouseholdPolicy.new(user1, household2)
      expect(policy.update?).to be false
    end

    it "denies guest users" do
      policy = HouseholdPolicy.new(nil, household1)
      expect(policy.update?).to be false
    end
  end

  describe "#destroy?" do
    it "denies all users from destroying households" do
      policy1 = HouseholdPolicy.new(user1, household1)
      policy2 = HouseholdPolicy.new(user1, household2)
      policy3 = HouseholdPolicy.new(nil, household1)
      
      expect(policy1.destroy?).to be false
      expect(policy2.destroy?).to be false
      expect(policy3.destroy?).to be false
    end
  end

  describe "Scope" do
    it "returns only the user's household" do
      household1 # Create household1
      household2 # Create household2
      
      scope = Pundit.policy_scope(user1, Household)
      
      expect(scope).to include(household1)
      expect(scope).not_to include(household2)
      expect(scope.count).to eq(1)
    end

    it "returns no households for guest users" do
      household1
      household2
      
      scope = Pundit.policy_scope(nil, Household)
      
      expect(scope).to be_empty
    end

    it "scopes correctly for different users" do
      household1 # Create household1
      household2 # Create household2
      
      scope1 = Pundit.policy_scope(user1, Household)
      scope2 = Pundit.policy_scope(user2, Household)
      
      expect(scope1).to include(household1)
      expect(scope1).not_to include(household2)
      
      expect(scope2).to include(household2)
      expect(scope2).not_to include(household1)
    end
  end
end
