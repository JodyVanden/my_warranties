# frozen_string_literal: true

class HouseholdPolicy < ApplicationPolicy
  # Users can only manage their own household
  def show?
    user.present? && record.id == user.household_id
  end

  def update?
    user.present? && record.id == user.household_id
  end

  def destroy?
    # Prevent accidental household deletion for now
    false
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.present?
        scope.where(id: user.household_id)
      else
        scope.none
      end
    end
  end
end
