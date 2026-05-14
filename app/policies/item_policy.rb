# frozen_string_literal: true

class ItemPolicy < ApplicationPolicy
  # Users can only access items belonging to their household
  def index?
    user.present?
  end

  def show?
    user.present? && record.household_id == user.household_id
  end

  def create?
    user.present?
  end

  def update?
    user.present? && record.household_id == user.household_id
  end

  def destroy?
    user.present? && record.household_id == user.household_id
  end

  def archive?
    update?
  end

  def unarchive?
    update?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.present?
        scope.where(household_id: user.household_id)
      else
        scope.none
      end
    end
  end
end
