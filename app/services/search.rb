class Search
  include ActionController::Helpers
  include Sortable

  def initialize(account_user, account, params, scope)
    @account_user = account_user
    @account = account
    @params = params
    @scope = scope
  end

  attr_accessor :account_user, :account, :params, :scope
end
