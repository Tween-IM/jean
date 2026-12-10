# frozen_string_literal: true

class User < ApplicationRecord
  # TMCP Protocol Section 4.1: Matrix identity mapping
  enum :status, { active: 0, suspended: 1, deactivated: 2 }, default: :active

  # Admin platform roles
  enum :platform_role, {
    none: "none",
    support: "support",
    compliance_officer: "compliance_officer",
    compliance_manager: "compliance_manager",
    operations_analyst: "operations_analyst",
    operations_manager: "operations_manager",
    finance_analyst: "finance_analyst",
    finance_manager: "finance_manager",
    risk_analyst: "risk_analyst",
    risk_manager: "risk_manager",
    product_manager: "product_manager",
    super_admin: "super_admin"
  }, prefix: :admin, default: :none

  # OAuth applications (Doorkeeper)
  has_many :oauth_applications, class_name: "Doorkeeper::Application", as: :owner

  # Mini-app installations
  has_many :miniapp_installations
  has_many :installed_miniapps, through: :miniapp_installations, source: :miniapp

  # Storage entries for mini-app data
  has_many :storage_entries

  # MFA methods
  has_many :mfa_methods
  has_one :incognito_alias, dependent: :destroy

  # Notification preferences
  has_many :notification_preferences, dependent: :destroy

  # Validations
  validates :matrix_user_id, presence: true, uniqueness: true
  validates :mas_user_id, uniqueness: true, allow_nil: true
  validates :matrix_username, presence: true, format: { with: /.+:.+\..+/, message: "must be in format username:homeserver" }
  validates :matrix_homeserver, presence: true

  # Contact discovery. A verified number is stored in E.164 so the Add Contact
  # endpoint can match without trusting client input.
  validates :phone_e164,
            uniqueness: true,
            allow_nil: true,
            format: { with: /\A\+[1-9]\d{7,14}\z/, message: "must be E.164" }

  # TMCP Protocol: Generate wallet_id if not present
  after_create :generate_wallet_id

  # Admin permission checks
  def platform_admin?
    platform_role != "none"
  end

  def has_admin_permission?(permission)
    return false unless platform_admin?
    return true if admin_super_admin?

    case permission
    when :view_users then true
    when :manage_users then false
    when :manage_messaging, :manage_identity then admin_operations_manager?
    when :view_messaging, :view_identity then admin_support? || admin_operations_manager?
    when :manage_savings, :manage_disputes then admin_operations_manager? || admin_finance_manager? || admin_compliance_manager?
    when :reject_kyc then admin_compliance_officer? || admin_compliance_manager?
    when :view_cards then admin_support? || commerce_operator? || admin_finance_analyst? || admin_finance_manager?
    when :manage_cards then admin_operations_manager? || admin_finance_manager?
    when :view_risk then admin_risk_analyst? || admin_risk_manager? || admin_compliance_manager?
    when :view_finance then admin_finance_analyst? || admin_finance_manager?
    when :view_social_moderation then admin_support? || admin_operations_manager? || admin_compliance_manager?
    when :manage_social_moderation then admin_operations_manager? || admin_compliance_manager?
    when :view_transactions then !admin_product_manager?
    when :view_wallets, :view_bank_accounts then admin_support? || admin_operations_manager? || admin_finance_analyst? || admin_finance_manager?
    when :manage_wallets then admin_operations_manager? || admin_finance_manager?
    when :view_pending_transfers, :manage_pending_transfers then admin_operations_manager?
    when :view_businesses then commerce_operator? || admin_finance_manager?
    when :view_kyc, :approve_kyc then admin_compliance_officer? || admin_compliance_manager?
    when :view_bills then admin_support? || admin_operations_analyst? || admin_operations_manager? || admin_finance_analyst? || admin_finance_manager?
    when :view_notifications then admin_support? || admin_operations_manager?
    when :view_api_keys, :manage_api_keys then false
    when :view_webhooks, :manage_webhooks then admin_operations_manager?
    when :view_mini_apps then admin_support? || admin_operations_analyst? || admin_operations_manager? || admin_compliance_officer? || admin_compliance_manager?
    when :manage_mini_apps then admin_operations_manager? || admin_compliance_manager? || admin_super_admin?
    when :view_oauth then admin_operations_manager? || admin_super_admin?
    when :manage_oauth then admin_super_admin?
    when :view_storage then admin_operations_manager? || admin_super_admin?
    when :view_gifts then admin_operations_manager? || admin_super_admin?
    when :view_approvals then admin_compliance_officer? || admin_compliance_manager? || admin_operations_manager?
    when :manage_approvals then admin_compliance_manager? || admin_operations_manager? || admin_super_admin?
    when :view_audit then admin_compliance_manager? || admin_super_admin?
    when :view_settings, :manage_settings then admin_super_admin?
    when :view_imports then admin_support? || admin_operations_analyst? || admin_operations_manager?
    when :manage_imports then admin_operations_manager?
    # Commerce operations. The platform itself runs the merchant that owns
    # every mirrored catalogue, so these surfaces are staffed, not automated.
    when :view_orders, :view_fulfillment, :view_storefronts, :view_catalog,
         :view_merchants, :view_categories
      commerce_operator?
    when :manage_orders, :manage_fulfillment, :manage_storefronts, :manage_catalog,
         :manage_merchants, :manage_categories
      admin_operations_manager?
    # Money movement is deliberately narrower than the rest of order handling.
    when :manage_refunds
      admin_operations_manager? || admin_compliance_manager?
    else false
    end
  end

  # Anyone who works the commerce desk: support answers questions about an
  # order, analysts and managers run it, compliance reviews it.
  def commerce_operator?
    admin_support? || admin_operations_analyst? || admin_operations_manager? ||
      admin_compliance_officer? || admin_compliance_manager?
  end

  private

  def generate_wallet_id
    # Match tween-pay format: tw_#{user.id} where id is database primary key
    if wallet_id.blank?
      update_column(:wallet_id, "tw_#{id}")
    end
  end
end
