# frozen_string_literal: true

# rubocop:disable Metrics/ClassLength
# == Schema Information
#
# Table name: order_sheets
#
#  id                   :bigint           not null, primary key
#  avod_budget          :boolean          default(FALSE)
#  base_budget          :boolean          default(FALSE)
#  budget_amount        :decimal(, )
#  budget_amount_type   :integer          default("net")
#  budget_assignment    :bigint
#  budget_type          :bigint
#  campaign_manager     :string
#  date_processed       :datetime
#  effective_end_date   :datetime
#  effective_start_date :datetime
#  external_budget_type :string
#  general_budget       :boolean          default(FALSE)
#  general_budget_type  :string
#  geo_target           :string
#  media_type           :string
#  name                 :string
#  notes                :text
#  progress             :string
#  request_type         :string
#  status               :integer          default("submitted")
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  user_id              :bigint
#
# Indexes
#
#  index_order_sheets_on_account_id  (account_id)
#  index_order_sheets_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class OrderSheet < ApplicationRecord
  include DateNormalizable
  include DateFormattable

  normalizes_dates :effective_start_date, :effective_end_date, :date_processed

  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :order_sheets, partial: "order_sheets/index_table_row", locals: {order_sheet: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :order_sheets, target: dom_id(self, :index_list_item) }

  has_paper_trail

  validate :general_budget_type_presence
  validate :validate_date_times
  before_validation :set_general_budget_flag
  before_validation :normalize_dates

  CSV_HEADERS = [
    "Sheet #",
    "Name",
    "Budget Amount",
    "Progress",
    "Date Processed",
    "Start Date",
    "End Date",
    "Campaign Manager",
    "Geo Target",
    "Budget Type",
    "Request Type",
    "Media Type",
    "Media Property"
  ].freeze

  # [
  #   sheet.id, sheet.name, sheet.budget_amount, sheet.status, sheet.date_processed,
  #   sheet.effective_start_date, sheet.effective_end_date, sheet.budget_type,
  #   sheet.media_type,sheet.request_type, sheet.budget_assignment,
  #   sheet.order_sheet_media_properties.first&.media_property&.name, sheet.geo_target
  # ]

  CAMPAIGN_MANAGERS = [
    "Max/Alex",
    "Matt/Kelly"
  ].freeze

  PROGRESS_OPTIONS = [
    "No Progress",
    "Budget/Pacing/Opty Done",
    "Platform Set/Running",
    "Ended"
  ].freeze

  # ActiveStorage Associations
  # has_one_attached :attachment
  has_many_attached :attachments

  has_many :order_sheet_media_properties, dependent: :destroy # , inverse_of: :order_sheet
  has_many :media_properties, through: :order_sheet_media_properties
  has_many :order_sheet_statuses, dependent: :destroy, inverse_of: :order_sheet

  belongs_to :user, optional: true
  belongs_to :account

  validates_presence_of :name, :budget_amount, :order_sheet_media_properties,
    :effective_start_date, :effective_end_date, :date_processed

  accepts_nested_attributes_for :order_sheet_media_properties
  accepts_nested_attributes_for :order_sheet_statuses

  # Scopes
  scope :base_budgets, ->(bool) { where(base_budget: bool) } # true = base budget sheets; false = non-base budget sheets
  scope :not_external, -> { where.not(budget_type: "external") }
  scope :not_avod, -> { where.not(budget_type: "avod") }
  scope :avods, -> { where(budget_type: "avod") }
  scope :externals, -> { where(budget_type: "external") }
  scope :created_between, ->(start_date, end_date) {
    where("effective_start_date >= ? AND effective_start_date <= ?", start_date, end_date)
  }
  scope :media_properties_by, ->(field, query) {
    joins(:media_properties).where("media_properties.\"#{field}\" = ?", query)
  }
  scope :by_campaign_manager, ->(query) { where("campaign_manager ILIKE ?", "%#{query}%") }
  # Retrieve records that have overlapping date ranges with the provided range
  scope :overlapping_date_range, lambda { |start_date, end_date|
    where(
      "(effective_start_date, effective_end_date) OVERLAPS (?, ?)",
      start_date, end_date
    )
  }

  def self.sorted_media_properties(name_order = "ASC")
    joins(:media_properties)
      .order("media_properties.name #{name_order}")
  end

  before_save :set_avod_budget

  def set_avod_budget
    self.avod_budget = true if budget_type == "avod"
  end

  enum :status, [:submitted, :approved, :expired, :archived, :active]

  enum :request_type, [:additional_media, :net_new_media]

  enum :budget_type, [:general, :avod, :external]

  enum :budget_amount_type, [:net, :gross], suffix: true

  def after_create_actions
    create_order_sheet_status_record
    notify_admin_created
    notify_user_created
  end

  def create_order_sheet_status_record
    order_sheet_statuses.create(name: status)
  end

  def notify_user_approved_os
    # OrderSheetApprovedMailer.notify(self).deliver_later
  end

  def notify_user_created
    OrderSheetCreationUserMailer.notify(self).deliver_later
  end

  def notify_user_updated
    # OrderSheetChangedUserMailer.notify(self).deliver_later
  end

  def notify_admin_created
    OrderSheetCreationAdminMailer.notify(self).deliver_later
  end

  def notify_admin_updated
    # OrderSheetChangedAdminMailer.notify(self).deliver_later
  end

  class << self
    def move_to_spaces
      OrderSheet.find_each do |order_sheet|
        order_sheet.attachments.each { |attachment| process_attachment(attachment) } if order_sheet.attachments.any?
      end
    end

    def progress_options
      PROGRESS_OPTIONS.map { |value| [value.titleize, value] }
    end

    # private

    def process_attachment(attachment)
      temp_download = download_attachment(attachment)
      new_blob = create_blob_from_attachment(attachment, temp_download)
      attach_new_blob(attachment, new_blob)
    ensure
      cleanup_temp_file(temp_download)
    end

    def download_attachment(attachment)
      temp_download = Tempfile.new(["attachment", ".tmp"]) # Ensure it creates a Tempfile
      temp_download.binmode
      temp_download.write(attachment.download)
      temp_download.rewind
      temp_download
    end

    def create_blob_from_attachment(attachment, temp_download)
      ActiveStorage::Blob.create_and_upload!(
        io: temp_download,
        filename: attachment.filename.to_s,
        content_type: attachment.content_type,
        metadata: nil, # Add any metadata if required
        service_name: :digitalocean_spaces # Specify the DigitalOcean service name
      )
    end

    def attach_new_blob(attachment, new_blob)
      attachment.record.attachments.attach(new_blob)
      # attachment.purge
    end

    def cleanup_temp_file(temp_download)
      puts temp_download.inspect
      temp_download&.close
      temp_download&.unlink
    end
  end

  def generate_pdf(user)
    Prawn::Document.new do |pdf|
      pdf.font "Helvetica"

      pdf.text "Order Sheet ##{id}", size: 20, style: :bold
      pdf.move_down 10
      pdf.text "<b>Name:</b> #{name}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Media Type:</b> #{media_type&.titleize}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Request Type:</b> #{request_type&.titleize}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Budget Amount:</b> #{ActiveSupport::NumberHelper.number_to_currency(budget_amount)}", inline_format: true
      pdf.move_down 5

      # Use the DateFormattable concern's format_date method
      pdf.text "<b>Effective Start Date:</b> #{format_date(effective_start_date)}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Effective End Date:</b> #{format_date(effective_end_date)}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Date Processed:</b> #{format_date(date_processed)}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Notes:</b> #{notes}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Campaign Manager:</b> #{campaign_manager}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Base Budget:</b> #{base_budget}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Budget Type:</b> #{budget_type_formatted}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Geo Target:</b> #{geo_target}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Submitted By:</b> #{order_sheet_statuses.where(name: "submitted").last&.submittor&.name}", inline_format: true
      pdf.move_down 5
      pdf.text "<b>Progress:</b> #{progress}", inline_format: true if user.admin?
      pdf.move_down 5
      sanitized_attachments = attachments.map do |a|
        a.blob&.filename.to_s.encode("Windows-1252", invalid: :replace, undef: :replace, replace: "")
      end
      pdf.text "<b>Attachments:</b> #{sanitized_attachments.join(", ")}", inline_format: true
    end.render
  end

  def budget_type_formatted
    if budget_type == "general"
      "General - #{general_budget_type}"
    elsif budget_type == "external"
      "External - #{external_budget_type}"
    else
      budget_type&.titleize
    end
  end

  def self.sortable_columns
    column_names + ["media_property"]
  end

  def dup_for_cloning
    cloned = dup
    cloned.name = "Copy of #{name}"

    # Set dates using Eastern Time for consistent display
    today = Time.current.in_time_zone("Eastern Time (US & Canada)").beginning_of_day
    next_month = today.next_month

    # Set processed date
    cloned.date_processed = today

    # Set effective dates to next month
    cloned.effective_start_date = next_month.beginning_of_month
    cloned.effective_end_date = next_month.end_of_month

    cloned.status = nil
    cloned.progress = nil

    # Copy over budget-related attributes
    cloned.budget_type = budget_type
    cloned.general_budget_type = general_budget_type if budget_type == "general"
    cloned.external_budget_type = external_budget_type if budget_type == "external"
    cloned.order_sheet_media_properties = order_sheet_media_properties.map(&:dup)
    cloned
  end

  # Class method to fix existing records
  def self.fix_all_dates!
    Rails.logger.info "Starting to fix dates for all OrderSheets"
    fixed_count = 0

    OrderSheet.find_each do |sheet|
      Rails.logger.info "Processing OrderSheet ##{sheet.id}"
      changes_made = false

      # Fix effective_start_date
      if sheet.effective_start_date.present?
        # Convert to date in Eastern Time
        eastern_date = sheet.effective_start_date.in_time_zone("Eastern Time (US & Canada)").to_date
        # Create a proper midnight time in Eastern Time
        proper_time = Time.use_zone("Eastern Time (US & Canada)") do
          Time.zone.local(eastern_date.year, eastern_date.month, eastern_date.day, 0, 0, 0)
        end
        # Convert to UTC for storage
        new_start_date = proper_time.utc

        if sheet.effective_start_date != new_start_date
          Rails.logger.info "Fixing effective_start_date for OrderSheet ##{sheet.id}: #{sheet.effective_start_date} -> #{new_start_date}"
          sheet.effective_start_date = new_start_date
          changes_made = true
        end
      end

      # Fix effective_end_date
      if sheet.effective_end_date.present?
        # Convert to date in Eastern Time
        eastern_date = sheet.effective_end_date.in_time_zone("Eastern Time (US & Canada)").to_date
        # Create a proper end of day time in Eastern Time
        proper_time = Time.use_zone("Eastern Time (US & Canada)") do
          Time.zone.local(eastern_date.year, eastern_date.month, eastern_date.day, 23, 59, 59)
        end
        # Convert to UTC for storage
        new_end_date = proper_time.utc

        if sheet.effective_end_date != new_end_date
          Rails.logger.info "Fixing effective_end_date for OrderSheet ##{sheet.id}: #{sheet.effective_end_date} -> #{new_end_date}"
          sheet.effective_end_date = new_end_date
          changes_made = true
        end
      end

      # Fix date_processed
      if sheet.date_processed.present?
        # Convert to date in Eastern Time
        eastern_date = sheet.date_processed.in_time_zone("Eastern Time (US & Canada)").to_date
        # Create a proper midnight time in Eastern Time
        proper_time = Time.use_zone("Eastern Time (US & Canada)") do
          Time.zone.local(eastern_date.year, eastern_date.month, eastern_date.day, 0, 0, 0)
        end
        # Convert to UTC for storage
        new_processed_date = proper_time.utc

        if sheet.date_processed != new_processed_date
          Rails.logger.info "Fixing date_processed for OrderSheet ##{sheet.id}: #{sheet.date_processed} -> #{new_processed_date}"
          sheet.date_processed = new_processed_date
          changes_made = true
        end
      end

      # Save if changes were made
      if changes_made
        sheet.save(validate: false)
        fixed_count += 1
      end
    end

    Rails.logger.info "Fixed dates for #{fixed_count} OrderSheets"
    fixed_count
  end

  def status_name
    status&.titleize
  end

  private

  def general_budget_type_presence
    if general_budget && general_budget_type.blank?
      errors.add(:general_budget_type, "must be provided when general budget is selected.")
    end
  end

  def set_general_budget_flag
    self.general_budget = true if budget_type == "general"
  end

  # Alias method for normalize_dates (included from DateNormalizable)
  def normalize_date_times
    normalize_dates
  end
end

# rubocop:enable Metrics/ClassLength
