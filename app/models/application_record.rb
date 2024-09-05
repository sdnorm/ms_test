class ApplicationRecord < ActiveRecord::Base
  include ActionView::RecordIdentifier
  include UpdatesSubscriptionQuantity

  primary_abstract_class

  # Orders results by column and direction
  def self.sort_by_params(column, direction)
    sortable_column = column.presence_in(sortable_columns) || "created_at"
    
    if self == OrderSheet && sortable_column == "media_property"
      self.sorted_media_properties(direction)
    else
      order(sortable_column => direction)
    end
  end

  # Returns an array of sortable columns on the model
  # Used with the Sortable controller concern
  #
  # Override this method to add/remove sortable columns
  def self.sortable_columns
    @sortable_columns ||= columns.map(&:name)
  end
end
