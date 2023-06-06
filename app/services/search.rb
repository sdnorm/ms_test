class Search
  include ActionController::Helpers
  include Sortable

  def initialize(account_user, account, params, scope, current_account_user)
    @account_user = account_user
    @account = account
    @params = params
    @scope = scope
    @current_account_user = current_account_user
  end

  attr_accessor :account_user, :account, :params, :scope, :current_account_user
end
