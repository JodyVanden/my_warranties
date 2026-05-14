require 'rails_helper'

RSpec.describe ItemPolicy, type: :policy do
  let(:household1) { create(:household) }
  let(:household2) { create(:household) }
  let(:user1) { create(:user, household: household1) }
  let(:user2) { create(:user, household: household2) }
  let(:item1) { create(:item, household: household1) }
  let(:item2) { create(:item, household: household2) }

  describe "#index?" do
    it "allows authenticated users" do
      policy = ItemPolicy.new(user1, Item)
      expect(policy.index?).to be true
    end

    it "denies guest users" do
      policy = ItemPolicy.new(nil, Item)
      expect(policy.index?).to be false
    end
  end

  describe "#show?" do
    it "allows users to view items in their household" do
      policy = ItemPolicy.new(user1, item1)
      expect(policy.show?).to be true
    end

    it "denies users from viewing items in other households" do
      policy = ItemPolicy.new(user1, item2)
      expect(policy.show?).to be false
    end

    it "denies guest users" do
      policy = ItemPolicy.new(nil, item1)
      expect(policy.show?).to be false
    end
  end

  describe "#create?" do
    it "allows authenticated users" do
      policy = ItemPolicy.new(user1, Item.new)
      expect(policy.create?).to be true
    end

    it "denies guest users" do
      policy = ItemPolicy.new(nil, Item.new)
      expect(policy.create?).to be false
    end
  end

  describe "#update?" do
    it "allows users to update items in their household" do
      policy = ItemPolicy.new(user1, item1)
      expect(policy.update?).to be true
    end

    it "denies users from updating items in other households" do
      policy = ItemPolicy.new(user1, item2)
      expect(policy.update?).to be false
    end

    it "denies guest users" do
      policy = ItemPolicy.new(nil, item1)
      expect(policy.update?).to be false
    end
  end

  describe "#destroy?" do
    it "allows users to destroy items in their household" do
      policy = ItemPolicy.new(user1, item1)
      expect(policy.destroy?).to be true
    end

    it "denies users from destroying items in other households" do
      policy = ItemPolicy.new(user1, item2)
      expect(policy.destroy?).to be false
    end

    it "denies guest users" do
      policy = ItemPolicy.new(nil, item1)
      expect(policy.destroy?).to be false
    end
  end

  describe "#archive?" do
    it "allows users to archive items in their household" do
      policy = ItemPolicy.new(user1, item1)
      expect(policy.archive?).to be true
    end

    it "denies users from archiving items in other households" do
      policy = ItemPolicy.new(user1, item2)
      expect(policy.archive?).to be false
    end
  end

  describe "#unarchive?" do
    it "allows users to unarchive items in their household" do
      policy = ItemPolicy.new(user1, item1)
      expect(policy.unarchive?).to be true
    end

    it "denies users from unarchiving items in other households" do
      policy = ItemPolicy.new(user1, item2)
      expect(policy.unarchive?).to be false
    end
  end

  describe "Scope" do
    it "returns items only from the user's household" do
      item1 # Create item in household1
      item2 # Create item in household2
      
      scope = Pundit.policy_scope(user1, Item)
      
      expect(scope).to include(item1)
      expect(scope).not_to include(item2)
    end

    it "returns no items for guest users" do
      item1
      item2
      
      scope = Pundit.policy_scope(nil, Item)
      
      expect(scope).to be_empty
    end

    it "scopes correctly for different users in different households" do
      item1 # Create item in household1
      item2 # Create item in household2
      
      scope1 = Pundit.policy_scope(user1, Item)
      scope2 = Pundit.policy_scope(user2, Item)
      
      expect(scope1).to include(item1)
      expect(scope1).not_to include(item2)
      
      expect(scope2).to include(item2)
      expect(scope2).not_to include(item1)
    end
  end
end
