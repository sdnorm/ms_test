class OrderSheetPolicy < ApplicationPolicy
  def generate_pdf?
    @account_user.admin?
  end
end
