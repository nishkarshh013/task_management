class UserPolicy < ApplicationPolicy

  def index?
    user.admin?
  end

  def show?
    user.admin? || user.id == record.id
  end

  def create?
    user.admin? || user.id == record.id
  end

  def update?
    user.admin? || user.id == record.id
  end

  def destroy?
    user.admin?
  end

  class Scope
    def resolve
      if user.admin?
        scope.all
      else
        scope.where(id: user.id)
      end
    end
  end
end