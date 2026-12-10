# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_09_160000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_audit_events", force: :cascade do |t|
    t.string "action", null: false
    t.string "actor_matrix_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "details", default: {}, null: false
    t.string "outcome", default: "success", null: false
    t.string "request_id"
    t.string "target"
    t.datetime "updated_at", null: false
    t.index ["actor_matrix_id"], name: "index_admin_audit_events_on_actor_matrix_id"
    t.index ["created_at"], name: "index_admin_audit_events_on_created_at"
    t.index ["request_id"], name: "index_admin_audit_events_on_request_id"
  end

  create_table "admin_oauth_grants", force: :cascade do |t|
    t.string "client_id", null: false
    t.datetime "created_at", null: false
    t.text "encrypted_credentials", null: false
    t.datetime "expires_at", null: false
    t.string "issuer", null: false
    t.text "scope", null: false
    t.string "session_digest", null: false
    t.datetime "session_expires_at", null: false
    t.string "subject", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["session_digest"], name: "index_admin_oauth_grants_on_session_digest", unique: true
    t.index ["session_expires_at"], name: "index_admin_oauth_grants_on_session_expires_at"
    t.index ["user_id"], name: "index_admin_oauth_grants_on_user_id"
  end

  create_table "authorization_approvals", force: :cascade do |t|
    t.string "approval_method"
    t.datetime "approved_at"
    t.datetime "created_at", null: false
    t.string "miniapp_id"
    t.string "scope"
    t.datetime "updated_at", null: false
    t.string "user_id"
    t.index ["miniapp_id"], name: "index_authorization_approvals_on_miniapp_id"
    t.index ["user_id"], name: "index_authorization_approvals_on_user_id"
  end

  create_table "commerce_cart_items", force: :cascade do |t|
    t.bigint "commerce_cart_id", null: false
    t.bigint "commerce_sku_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", null: false
    t.integer "line_total_cents", null: false
    t.integer "quantity", null: false
    t.integer "unit_price_cents", null: false
    t.datetime "updated_at", null: false
    t.index ["commerce_cart_id", "commerce_sku_id"], name: "index_commerce_cart_items_unique_sku", unique: true
    t.index ["commerce_cart_id"], name: "index_commerce_cart_items_on_commerce_cart_id"
    t.index ["commerce_sku_id"], name: "index_commerce_cart_items_on_commerce_sku_id"
  end

  create_table "commerce_carts", force: :cascade do |t|
    t.string "buyer_user_id", null: false
    t.string "cart_id", null: false
    t.bigint "commerce_merchant_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "NGN", null: false
    t.integer "discount_cents", default: 0, null: false
    t.integer "shipping_cents", default: 0, null: false
    t.string "status", default: "active", null: false
    t.integer "subtotal_cents", default: 0, null: false
    t.integer "tax_cents", default: 0, null: false
    t.integer "total_cents", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["buyer_user_id", "status"], name: "index_commerce_carts_on_buyer_user_id_and_status"
    t.index ["cart_id"], name: "index_commerce_carts_on_cart_id", unique: true
    t.index ["commerce_merchant_id"], name: "index_commerce_carts_on_commerce_merchant_id"
  end

  create_table "commerce_categories", force: :cascade do |t|
    t.string "category_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "icon"
    t.string "name", null: false
    t.bigint "parent_id"
    t.integer "product_count", default: 0
    t.string "slug", null: false
    t.integer "sort_order", default: 0
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_commerce_categories_on_category_id", unique: true
    t.index ["parent_id"], name: "index_commerce_categories_on_parent_id"
    t.index ["slug"], name: "index_commerce_categories_on_slug", unique: true
    t.index ["status"], name: "index_commerce_categories_on_status"
  end

  create_table "commerce_change_orders", force: :cascade do |t|
    t.datetime "accepted_at"
    t.string "accepted_by_user_id"
    t.bigint "amount_delta_cents", default: 0, null: false
    t.string "change_order_id", null: false
    t.bigint "commerce_order_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "deadline_delta", default: {}, null: false
    t.string "proposer_user_id", null: false
    t.jsonb "scope_delta", default: {}, null: false
    t.string "status", default: "proposed", null: false
    t.datetime "updated_at", null: false
    t.index ["change_order_id"], name: "index_commerce_change_orders_on_change_order_id", unique: true
    t.index ["commerce_order_id", "status"], name: "index_commerce_change_orders_on_commerce_order_id_and_status"
    t.index ["commerce_order_id"], name: "index_commerce_change_orders_on_commerce_order_id"
  end

  create_table "commerce_checkouts", force: :cascade do |t|
    t.string "buyer_user_id", null: false
    t.string "checkout_id", null: false
    t.bigint "commerce_cart_id", null: false
    t.bigint "commerce_merchant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "idempotency_key"
    t.jsonb "metadata", default: {}, null: false
    t.string "order_id"
    t.string "payment_id"
    t.string "shipping_address_line1"
    t.string "shipping_address_line2"
    t.string "shipping_city"
    t.string "shipping_country", default: "NG"
    t.string "shipping_phone"
    t.string "shipping_postal_code"
    t.string "shipping_state"
    t.string "status", default: "created", null: false
    t.datetime "updated_at", null: false
    t.index ["buyer_user_id", "idempotency_key"], name: "index_commerce_checkouts_on_buyer_user_id_and_idempotency_key", unique: true, where: "(idempotency_key IS NOT NULL)"
    t.index ["buyer_user_id", "status"], name: "index_commerce_checkouts_on_buyer_user_id_and_status"
    t.index ["checkout_id"], name: "index_commerce_checkouts_on_checkout_id", unique: true
    t.index ["commerce_cart_id"], name: "index_commerce_checkouts_on_commerce_cart_id"
    t.index ["commerce_merchant_id"], name: "index_commerce_checkouts_on_commerce_merchant_id"
    t.index ["payment_id"], name: "index_commerce_checkouts_on_payment_id"
  end

  create_table "commerce_conversations", force: :cascade do |t|
    t.datetime "buyer_last_read_at"
    t.string "buyer_user_id", null: false
    t.string "conversation_id", null: false
    t.datetime "created_at", null: false
    t.string "dm_offered_by"
    t.string "dm_room_id"
    t.datetime "last_message_at"
    t.string "matrix_room_id"
    t.string "product_id", null: false
    t.datetime "seller_last_read_at"
    t.string "status", default: "open", null: false
    t.datetime "updated_at", null: false
    t.index ["buyer_user_id", "product_id"], name: "index_commerce_conversations_on_buyer_user_id_and_product_id", unique: true
    t.index ["buyer_user_id"], name: "index_commerce_conversations_on_buyer_user_id"
    t.index ["conversation_id"], name: "index_commerce_conversations_on_conversation_id", unique: true
  end

  create_table "commerce_dispute_evidence", force: :cascade do |t|
    t.text "caption"
    t.bigint "commerce_dispute_id", null: false
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "evidence_id", null: false
    t.string "media_type", null: false
    t.bigint "size_bytes"
    t.datetime "updated_at", null: false
    t.datetime "uploaded_at", null: false
    t.string "uploaded_by_user_id", null: false
    t.string "url", null: false
    t.index ["commerce_dispute_id", "uploaded_at"], name: "idx_on_commerce_dispute_id_uploaded_at_b154cbc632"
    t.index ["commerce_dispute_id"], name: "index_commerce_dispute_evidence_on_commerce_dispute_id"
    t.index ["evidence_id"], name: "index_commerce_dispute_evidence_on_evidence_id", unique: true
  end

  create_table "commerce_disputes", force: :cascade do |t|
    t.bigint "commerce_order_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "dispute_id", null: false
    t.datetime "opened_at", null: false
    t.string "opened_by_user_id", null: false
    t.string "protected_payment_id"
    t.string "reason", null: false
    t.jsonb "resolution", default: {}, null: false
    t.datetime "resolved_at"
    t.string "resolved_by_user_id"
    t.jsonb "snapshots", default: {}, null: false
    t.string "status", default: "open", null: false
    t.datetime "updated_at", null: false
    t.index ["commerce_order_id", "status"], name: "index_commerce_disputes_on_commerce_order_id_and_status"
    t.index ["commerce_order_id"], name: "index_commerce_disputes_on_commerce_order_id"
    t.index ["dispute_id"], name: "index_commerce_disputes_on_dispute_id", unique: true
  end

  create_table "commerce_dm_rooms", force: :cascade do |t|
    t.string "buyer_user_id", null: false
    t.datetime "created_at", null: false
    t.string "matrix_room_id", null: false
    t.string "seller_user_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["buyer_user_id", "seller_user_id"], name: "index_commerce_dm_rooms_on_buyer_and_seller", unique: true
    t.index ["matrix_room_id"], name: "index_commerce_dm_rooms_on_matrix_room_id", unique: true
    t.index ["seller_user_id"], name: "index_commerce_dm_rooms_on_seller_user_id"
  end

  create_table "commerce_fulfillment_events", force: :cascade do |t|
    t.string "actor_user_id"
    t.bigint "commerce_fulfillment_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "data", default: {}, null: false
    t.string "event_id", null: false
    t.string "event_type", null: false
    t.datetime "occurred_at", null: false
    t.datetime "updated_at", null: false
    t.index ["commerce_fulfillment_id", "occurred_at"], name: "idx_commerce_fulfillment_events_timeline"
    t.index ["commerce_fulfillment_id"], name: "index_commerce_fulfillment_events_on_commerce_fulfillment_id"
    t.index ["event_id"], name: "index_commerce_fulfillment_events_on_event_id", unique: true
  end

  create_table "commerce_fulfillments", force: :cascade do |t|
    t.datetime "accepted_at"
    t.bigint "commerce_order_id", null: false
    t.datetime "created_at", null: false
    t.datetime "delivered_at"
    t.string "fulfillment_id", null: false
    t.string "kind", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "provider"
    t.datetime "shipped_at"
    t.string "status", default: "unfulfilled", null: false
    t.string "tracking_number"
    t.string "tracking_url"
    t.datetime "updated_at", null: false
    t.string "updated_by_user_id"
    t.index ["commerce_order_id", "status"], name: "index_commerce_fulfillments_on_commerce_order_id_and_status"
    t.index ["commerce_order_id"], name: "index_commerce_fulfillments_on_commerce_order_id"
    t.index ["fulfillment_id"], name: "index_commerce_fulfillments_on_fulfillment_id", unique: true
  end

  create_table "commerce_merchants", force: :cascade do |t|
    t.text "about"
    t.string "address_line1"
    t.string "address_line2"
    t.string "banner_url"
    t.string "business_type", default: "individual"
    t.string "city"
    t.integer "commission_rate", default: 500
    t.string "country", default: "NG"
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.string "email"
    t.string "logo_url"
    t.string "merchant_id", null: false
    t.string "miniapp_id", null: false
    t.string "owner_user_id"
    t.jsonb "payout_settings", default: {}
    t.string "phone"
    t.jsonb "policies", default: {}
    t.string "registration_number"
    t.jsonb "social_links", default: {}
    t.string "state"
    t.string "status", default: "pending_review", null: false
    t.boolean "system_owned", default: false, null: false
    t.datetime "updated_at", null: false
    t.datetime "verified_at"
    t.string "wallet_id", null: false
    t.string "webhook_url"
    t.string "website"
    t.index ["business_type"], name: "index_commerce_merchants_on_business_type"
    t.index ["merchant_id"], name: "index_commerce_merchants_on_merchant_id", unique: true
    t.index ["miniapp_id"], name: "index_commerce_merchants_on_miniapp_id"
    t.index ["status"], name: "index_commerce_merchants_on_status"
    t.index ["system_owned"], name: "index_commerce_merchants_on_system_owned", where: "system_owned"
    t.index ["verified_at"], name: "index_commerce_merchants_on_verified_at"
  end

  create_table "commerce_offers", force: :cascade do |t|
    t.datetime "accepted_at"
    t.string "accepted_by_user_id"
    t.bigint "buyer_fee_cents", default: 0, null: false
    t.bigint "commission_cents", default: 0, null: false
    t.string "conversation_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "NGN", null: false
    t.bigint "delivery_fee_cents", default: 0, null: false
    t.bigint "discount_cents", default: 0, null: false
    t.datetime "expires_at"
    t.string "offer_id", null: false
    t.string "offer_type", default: "product", null: false
    t.string "order_id"
    t.string "parent_offer_id"
    t.string "proposer_user_id", null: false
    t.string "recipient_user_id", null: false
    t.datetime "responded_at"
    t.bigint "seller_proceeds_cents", default: 0, null: false
    t.string "status", default: "draft", null: false
    t.bigint "subtotal_cents", default: 0, null: false
    t.string "superseded_by_offer_id"
    t.jsonb "terms_json", default: {}, null: false
    t.bigint "total_cents", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "version", default: 1, null: false
    t.index ["conversation_id", "version"], name: "index_commerce_offers_on_conversation_id_and_version"
    t.index ["offer_id"], name: "index_commerce_offers_on_offer_id", unique: true
    t.index ["order_id"], name: "index_commerce_offers_on_order_id"
    t.index ["parent_offer_id"], name: "index_commerce_offers_on_parent_offer_id"
    t.index ["status"], name: "index_commerce_offers_on_status"
  end

  create_table "commerce_order_items", force: :cascade do |t|
    t.string "brand"
    t.bigint "commerce_order_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", null: false
    t.integer "line_total_cents", null: false
    t.string "product_id", null: false
    t.string "product_media_url"
    t.string "product_name"
    t.integer "quantity", null: false
    t.string "sku_id", null: false
    t.integer "source_price_cents"
    t.string "supplier_id"
    t.string "supplier_name"
    t.string "supplier_platform"
    t.text "supplier_url"
    t.string "title", null: false
    t.integer "unit_price_cents", null: false
    t.datetime "updated_at", null: false
    t.jsonb "variant_attributes", default: {}
    t.index ["commerce_order_id"], name: "index_commerce_order_items_on_commerce_order_id"
  end

  create_table "commerce_orders", force: :cascade do |t|
    t.string "accepted_offer_id"
    t.string "buyer_user_id", null: false
    t.bigint "commerce_merchant_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "NGN", null: false
    t.integer "discount_cents", default: 0, null: false
    t.string "fulfillment_status", default: "unfulfilled", null: false
    t.string "fulfillment_type", default: "shipment", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "order_id", null: false
    t.string "payment_id", null: false
    t.string "protected_payment_id"
    t.string "protection_status", default: "not_eligible", null: false
    t.string "shipping_address_line1"
    t.string "shipping_address_line2"
    t.integer "shipping_cents", default: 0, null: false
    t.string "shipping_city"
    t.string "shipping_country", default: "NG"
    t.string "shipping_phone"
    t.string "shipping_postal_code"
    t.string "shipping_state"
    t.string "source", default: "storefront", null: false
    t.string "status", default: "pending_payment", null: false
    t.integer "subtotal_cents", default: 0, null: false
    t.integer "tax_cents", default: 0, null: false
    t.integer "terms_version", default: 1, null: false
    t.integer "total_cents", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["buyer_user_id", "status"], name: "index_commerce_orders_on_buyer_user_id_and_status"
    t.index ["commerce_merchant_id"], name: "index_commerce_orders_on_commerce_merchant_id"
    t.index ["order_id"], name: "index_commerce_orders_on_order_id", unique: true
    t.index ["payment_id"], name: "index_commerce_orders_on_payment_id"
    t.index ["protected_payment_id"], name: "index_commerce_orders_on_protected_payment_id", unique: true, where: "(protected_payment_id IS NOT NULL)"
    t.index ["protection_status"], name: "index_commerce_orders_on_protection_status"
    t.index ["source"], name: "index_commerce_orders_on_source"
  end

  create_table "commerce_payouts", force: :cascade do |t|
    t.integer "amount_cents", null: false
    t.bigint "commerce_merchant_id", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.string "currency", default: "NGN", null: false
    t.string "destination_account_number"
    t.string "destination_bank_code"
    t.string "destination_bank_name"
    t.jsonb "metadata", default: {}
    t.string "order_id"
    t.string "payout_id", null: false
    t.string "payout_method"
    t.datetime "processed_at"
    t.string "reference_id"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["commerce_merchant_id", "status"], name: "index_commerce_payouts_on_commerce_merchant_id_and_status"
    t.index ["commerce_merchant_id"], name: "index_commerce_payouts_on_commerce_merchant_id"
    t.index ["order_id"], name: "index_commerce_payouts_on_order_id"
    t.index ["payout_id"], name: "index_commerce_payouts_on_payout_id", unique: true
    t.index ["reference_id"], name: "index_commerce_payouts_on_reference_id", unique: true
  end

  create_table "commerce_pickup_codes", force: :cascade do |t|
    t.string "code_hash", null: false
    t.bigint "commerce_fulfillment_id", null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.datetime "used_at"
    t.index ["code_hash"], name: "index_commerce_pickup_codes_on_code_hash", unique: true
    t.index ["commerce_fulfillment_id", "status"], name: "idx_on_commerce_fulfillment_id_status_7f95e6ab90"
    t.index ["commerce_fulfillment_id"], name: "index_commerce_pickup_codes_on_commerce_fulfillment_id"
  end

  create_table "commerce_procurements", force: :cascade do |t|
    t.bigint "commerce_order_id", null: false
    t.bigint "commerce_order_item_id", null: false
    t.integer "cost_cents"
    t.string "courier"
    t.datetime "created_at", null: false
    t.string "currency"
    t.datetime "delivered_at"
    t.datetime "dispatched_at"
    t.string "external_order_ref"
    t.text "notes"
    t.datetime "ordered_at"
    t.datetime "received_at"
    t.string "started_by_user_id"
    t.string "status", default: "pending", null: false
    t.string "supplier_name"
    t.string "supplier_platform"
    t.text "supplier_url"
    t.string "tracking_number"
    t.datetime "updated_at", null: false
    t.index ["commerce_order_id"], name: "index_commerce_procurements_on_commerce_order_id"
    t.index ["commerce_order_item_id"], name: "index_commerce_procurements_on_commerce_order_item_id", unique: true
    t.index ["status", "created_at"], name: "index_commerce_procurements_on_status_and_created_at"
    t.index ["status"], name: "index_commerce_procurements_on_status"
  end

  create_table "commerce_product_shippings", force: :cascade do |t|
    t.bigint "commerce_product_id", null: false
    t.bigint "commerce_shipping_profile_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["commerce_product_id", "commerce_shipping_profile_id"], name: "index_product_shippings_on_product_and_profile", unique: true
    t.index ["commerce_product_id"], name: "index_commerce_product_shippings_on_commerce_product_id"
    t.index ["commerce_shipping_profile_id"], name: "idx_on_commerce_shipping_profile_id_edbda96abb"
  end

  create_table "commerce_products", force: :cascade do |t|
    t.string "badges", default: [], null: false, array: true
    t.string "brand"
    t.bigint "category_id"
    t.bigint "commerce_merchant_id", null: false
    t.bigint "commerce_storefront_id"
    t.string "condition", default: "new"
    t.datetime "created_at", null: false
    t.text "description"
    t.jsonb "dimensions", default: {}
    t.boolean "featured", default: false
    t.jsonb "identifiers", default: {}, null: false
    t.jsonb "media_urls", default: [], null: false
    t.string "product_id", null: false
    t.decimal "rating_average", precision: 3, scale: 2
    t.integer "rating_count", default: 0
    t.integer "sales_count", default: 0
    t.text "seo_description"
    t.string "seo_title"
    t.jsonb "shipping", default: {}, null: false
    t.text "short_description"
    t.string "source_category_path", default: [], null: false, array: true
    t.string "source_id"
    t.jsonb "source_payload", default: {}, null: false
    t.string "source_platform"
    t.integer "source_price_cents"
    t.datetime "source_synced_at"
    t.text "source_url"
    t.jsonb "specifications", default: {}, null: false
    t.string "status", default: "draft", null: false
    t.jsonb "stock", default: {}, null: false
    t.string "store_type", default: "marketplace", null: false
    t.bigint "subcategory_id"
    t.string "supplier_id"
    t.string "supplier_name"
    t.string "supplier_platform"
    t.text "supplier_url"
    t.string "tags", default: [], array: true
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.jsonb "variants", default: {}, null: false
    t.integer "view_count", default: 0
    t.jsonb "warranty", default: {}, null: false
    t.integer "weight_grams"
    t.index ["brand"], name: "index_commerce_products_on_brand"
    t.index ["category_id"], name: "index_commerce_products_on_category_id"
    t.index ["commerce_merchant_id", "status"], name: "index_commerce_products_on_commerce_merchant_id_and_status"
    t.index ["commerce_merchant_id"], name: "index_commerce_products_on_commerce_merchant_id"
    t.index ["commerce_storefront_id"], name: "index_commerce_products_on_commerce_storefront_id"
    t.index ["featured"], name: "index_commerce_products_on_featured"
    t.index ["product_id"], name: "index_commerce_products_on_product_id", unique: true
    t.index ["source_platform", "source_id"], name: "index_commerce_products_on_source_identity", unique: true, where: "((source_platform IS NOT NULL) AND (source_id IS NOT NULL))"
    t.index ["supplier_id"], name: "index_commerce_products_on_supplier_id"
    t.index ["supplier_name"], name: "index_commerce_products_on_supplier_name"
    t.index ["tags"], name: "index_commerce_products_on_tags", using: :gin
  end

  create_table "commerce_promotions", force: :cascade do |t|
    t.integer "budget_cents"
    t.bigint "commerce_merchant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "end_at"
    t.string "name"
    t.string "promotion_id", null: false
    t.integer "spent_cents", default: 0
    t.datetime "start_at"
    t.string "status", default: "draft", null: false
    t.jsonb "targeting", default: {}
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["commerce_merchant_id", "status"], name: "index_commerce_promotions_on_commerce_merchant_id_and_status"
    t.index ["commerce_merchant_id"], name: "index_commerce_promotions_on_commerce_merchant_id"
    t.index ["promotion_id"], name: "index_commerce_promotions_on_promotion_id", unique: true
  end

  create_table "commerce_protected_payment_callbacks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "event_id", null: false
    t.string "event_type", null: false
    t.jsonb "payload", default: {}, null: false
    t.datetime "processed_at"
    t.string "protected_payment_id"
    t.string "status", default: "processed", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_commerce_protected_payment_callbacks_on_event_id", unique: true
    t.index ["protected_payment_id"], name: "idx_on_protected_payment_id_20b28cb99c"
  end

  create_table "commerce_reviews", force: :cascade do |t|
    t.text "body"
    t.string "buyer_user_id", null: false
    t.bigint "commerce_merchant_id", null: false
    t.bigint "commerce_order_id"
    t.bigint "commerce_product_id"
    t.datetime "created_at", null: false
    t.integer "helpful_count", default: 0
    t.text "helpful_voter_ids", default: [], array: true
    t.boolean "imported", default: false, null: false
    t.boolean "is_anonymous", default: false, null: false
    t.integer "rating", null: false
    t.datetime "review_date"
    t.string "review_id", null: false
    t.string "reviewer_display_name"
    t.string "reviewer_handle"
    t.jsonb "source_payload", default: {}, null: false
    t.string "source_platform"
    t.string "source_review_id"
    t.string "status", default: "pending", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["buyer_user_id", "commerce_product_id"], name: "idx_on_buyer_user_id_commerce_product_id_3ccbfd2e61", unique: true, where: "(commerce_product_id IS NOT NULL)"
    t.index ["commerce_merchant_id", "status"], name: "index_commerce_reviews_on_commerce_merchant_id_and_status"
    t.index ["commerce_merchant_id"], name: "index_commerce_reviews_on_commerce_merchant_id"
    t.index ["commerce_order_id"], name: "index_commerce_reviews_on_commerce_order_id"
    t.index ["commerce_product_id", "status"], name: "index_commerce_reviews_on_commerce_product_id_and_status"
    t.index ["commerce_product_id"], name: "index_commerce_reviews_on_commerce_product_id"
    t.index ["helpful_voter_ids"], name: "index_commerce_reviews_on_helpful_voter_ids", using: :gin
    t.index ["review_id"], name: "index_commerce_reviews_on_review_id", unique: true
    t.index ["source_platform", "source_review_id"], name: "index_commerce_reviews_on_source_identity", unique: true, where: "((source_platform IS NOT NULL) AND (source_review_id IS NOT NULL))"
  end

  create_table "commerce_service_milestones", force: :cascade do |t|
    t.bigint "amount_cents", default: 0, null: false
    t.bigint "commerce_order_id", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.string "currency", default: "NGN", null: false
    t.text "description"
    t.jsonb "evidence", default: [], null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "milestone_id", null: false
    t.datetime "released_at"
    t.datetime "scheduled_at"
    t.string "status", default: "pending", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["commerce_order_id", "status"], name: "idx_on_commerce_order_id_status_8480e0c225"
    t.index ["commerce_order_id"], name: "index_commerce_service_milestones_on_commerce_order_id"
    t.index ["milestone_id"], name: "index_commerce_service_milestones_on_milestone_id", unique: true
  end

  create_table "commerce_shipping_profiles", force: :cascade do |t|
    t.bigint "commerce_merchant_id", null: false
    t.datetime "created_at", null: false
    t.integer "free_shipping_threshold_cents"
    t.string "name", null: false
    t.string "origin_warehouse_id"
    t.integer "processing_time_days", default: 1
    t.string "shipping_profile_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.jsonb "zones", default: [], null: false
    t.index ["commerce_merchant_id", "status"], name: "idx_on_commerce_merchant_id_status_16f0e62a97"
    t.index ["commerce_merchant_id"], name: "index_commerce_shipping_profiles_on_commerce_merchant_id"
    t.index ["shipping_profile_id"], name: "index_commerce_shipping_profiles_on_shipping_profile_id", unique: true
  end

  create_table "commerce_skus", force: :cascade do |t|
    t.bigint "commerce_product_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", null: false
    t.string "image_url"
    t.string "inventory_status", default: "in_stock", null: false
    t.integer "price_cents", null: false
    t.json "properties", default: {}, null: false
    t.integer "quantity_available"
    t.string "sku_id", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["commerce_product_id", "inventory_status"], name: "idx_on_commerce_product_id_inventory_status_95970cbd24"
    t.index ["commerce_product_id"], name: "index_commerce_skus_on_commerce_product_id"
    t.index ["sku_id"], name: "index_commerce_skus_on_sku_id", unique: true
  end

  create_table "commerce_storefronts", force: :cascade do |t|
    t.text "about"
    t.string "accent_color", default: "#7C3AED"
    t.boolean "allow_promotion", default: true, null: false
    t.string "banner_url"
    t.bigint "commerce_merchant_id", null: false
    t.text "contact_address"
    t.string "contact_email"
    t.string "contact_phone"
    t.string "contact_website"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.text "description"
    t.string "display_name", null: false
    t.boolean "featured", default: false
    t.boolean "is_default", default: false
    t.string "logo_url"
    t.integer "order_count", default: 0
    t.jsonb "policies", default: {}
    t.integer "product_count", default: 0
    t.decimal "rating_average", precision: 3, scale: 2
    t.integer "rating_count", default: 0
    t.text "seo_description"
    t.string "seo_title"
    t.string "slug", null: false
    t.jsonb "social_links", default: {}, null: false
    t.boolean "social_share_enabled", default: true
    t.string "source_id"
    t.string "source_kind"
    t.jsonb "source_payload", default: {}, null: false
    t.string "source_platform"
    t.datetime "source_synced_at"
    t.text "source_url"
    t.string "status", default: "draft", null: false
    t.string "store_type", default: "marketplace", null: false
    t.string "store_url_slug"
    t.string "storefront_id", null: false
    t.datetime "updated_at", null: false
    t.integer "view_count", default: 0
    t.index ["commerce_merchant_id", "slug"], name: "index_commerce_storefronts_on_commerce_merchant_id_and_slug", unique: true
    t.index ["commerce_merchant_id"], name: "index_commerce_storefronts_on_commerce_merchant_id"
    t.index ["deleted_at"], name: "index_commerce_storefronts_on_deleted_at"
    t.index ["featured"], name: "index_commerce_storefronts_on_featured"
    t.index ["source_platform", "source_kind", "source_id"], name: "index_commerce_storefronts_on_source_identity"
    t.index ["status"], name: "index_commerce_storefronts_on_status"
    t.index ["store_url_slug"], name: "index_commerce_storefronts_on_store_url_slug", unique: true
    t.index ["storefront_id"], name: "index_commerce_storefronts_on_storefront_id", unique: true
  end

  create_table "commerce_warehouses", force: :cascade do |t|
    t.string "address_line1"
    t.string "address_line2"
    t.string "city"
    t.bigint "commerce_merchant_id", null: false
    t.string "country", default: "NG"
    t.datetime "created_at", null: false
    t.boolean "is_default", default: false
    t.string "name", null: false
    t.string "phone"
    t.string "postal_code"
    t.string "state"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.string "warehouse_id", null: false
    t.index ["commerce_merchant_id", "status"], name: "index_commerce_warehouses_on_commerce_merchant_id_and_status"
    t.index ["commerce_merchant_id"], name: "index_commerce_warehouses_on_commerce_merchant_id"
    t.index ["warehouse_id"], name: "index_commerce_warehouses_on_warehouse_id", unique: true
  end

  create_table "contact_shares", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "from_user_id", null: false
    t.string "to_user_id", null: false
    t.datetime "updated_at", null: false
    t.index ["from_user_id", "to_user_id"], name: "index_contact_shares_on_from_user_id_and_to_user_id", unique: true
    t.index ["to_user_id"], name: "index_contact_shares_on_to_user_id"
  end

  create_table "incognito_aliases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "display_name"
    t.string "handle", null: false
    t.string "matrix_user_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["handle"], name: "index_incognito_aliases_on_handle", unique: true
    t.index ["matrix_user_id"], name: "index_incognito_aliases_on_matrix_user_id", unique: true
    t.index ["user_id"], name: "index_incognito_aliases_on_user_id", unique: true
  end

  create_table "mfa_methods", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "device_id"
    t.boolean "enabled"
    t.string "method_type"
    t.text "public_key"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_mfa_methods_on_user_id"
  end

  create_table "mini_app_appeals", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "miniapp_id"
    t.text "reason"
    t.string "status"
    t.text "supporting_info"
    t.datetime "updated_at", null: false
    t.string "user_id"
    t.index ["miniapp_id"], name: "index_mini_app_appeals_on_miniapp_id"
    t.index ["user_id"], name: "index_mini_app_appeals_on_user_id"
  end

  create_table "mini_app_automated_checks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "csp_valid"
    t.boolean "dependency_scan_passed"
    t.boolean "https_only"
    t.string "miniapp_id"
    t.boolean "no_credentials"
    t.boolean "no_obfuscation"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["miniapp_id"], name: "index_mini_app_automated_checks_on_miniapp_id"
  end

  create_table "mini_apps", force: :cascade do |t|
    t.string "app_id"
    t.integer "classification"
    t.string "client_type", default: "public", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "developer_name"
    t.string "developer_user_id"
    t.integer "install_count", default: 0
    t.json "manifest"
    t.string "name"
    t.text "rejection_reason"
    t.datetime "reviewed_at"
    t.integer "reviewer_id"
    t.text "revision_request"
    t.datetime "revision_requested_at"
    t.integer "status"
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.string "version"
    t.index ["app_id"], name: "index_mini_apps_on_app_id"
    t.index ["client_type"], name: "index_mini_apps_on_client_type"
    t.index ["developer_user_id"], name: "index_mini_apps_on_developer_user_id"
  end

  create_table "miniapp_installations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "installed_at"
    t.datetime "last_used_at"
    t.integer "mini_app_id", null: false
    t.integer "status"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.string "version"
    t.index ["mini_app_id"], name: "index_miniapp_installations_on_mini_app_id"
    t.index ["user_id"], name: "index_miniapp_installations_on_user_id"
  end

  create_table "notification_preferences", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "channel", null: false, comment: "in_app, push, email"
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true, null: false
    t.string "notification_type", default: "all", null: false, comment: "all, social, commerce, payment, system"
    t.datetime "updated_at", null: false
    t.string "user_id", null: false, comment: "Matrix user ID"
    t.index ["user_id", "channel", "notification_type"], name: "idx_notif_prefs_unique", unique: true
    t.index ["user_id"], name: "index_notification_preferences_on_user_id"
  end

  create_table "notifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "actor_id", comment: "Actor matrix_user_id (null for system)"
    t.text "body"
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}
    t.string "notification_type", null: false, comment: "like, comment, follow, mention, payment, system"
    t.datetime "read_at"
    t.string "source", default: "social", null: false, comment: "social, matrix, tweenpay, system"
    t.string "target_id"
    t.string "target_type", comment: "post, comment, creator, room, payment"
    t.string "title"
    t.datetime "updated_at", null: false
    t.string "user_id", null: false, comment: "Recipient matrix_user_id"
    t.index ["notification_type", "user_id"], name: "index_notifications_on_type_and_user_id"
    t.index ["source", "user_id"], name: "index_notifications_on_source_and_user_id"
    t.index ["user_id", "created_at"], name: "index_notifications_on_user_id_and_created_at"
    t.index ["user_id", "read_at"], name: "index_notifications_on_user_id_and_read_at"
  end

  create_table "oauth_access_grants", force: :cascade do |t|
    t.integer "application_id", null: false
    t.datetime "created_at", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.integer "resource_owner_id", null: false
    t.datetime "revoked_at"
    t.string "scopes", default: "", null: false
    t.string "token", null: false
    t.index ["application_id"], name: "index_oauth_access_grants_on_application_id"
    t.index ["resource_owner_id"], name: "index_oauth_access_grants_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", force: :cascade do |t|
    t.integer "application_id", null: false
    t.datetime "created_at", null: false
    t.integer "expires_in"
    t.string "previous_refresh_token", default: "", null: false
    t.string "refresh_token"
    t.integer "resource_owner_id"
    t.datetime "revoked_at"
    t.string "scopes"
    t.string "token", null: false
    t.index ["application_id"], name: "index_oauth_access_tokens_on_application_id"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", force: :cascade do |t|
    t.boolean "confidential", default: true, null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.string "secret", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "phone_contact_hashes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "phone_hash", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["phone_hash", "user_id"], name: "index_phone_contact_hashes_on_phone_hash_and_user_id", unique: true
    t.index ["user_id"], name: "index_phone_contact_hashes_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "data"
    t.string "session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id"], name: "index_sessions_on_session_id", unique: true
    t.index ["updated_at"], name: "index_sessions_on_updated_at"
  end

  create_table "social_bookmarks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "social_post_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["social_post_id", "user_id"], name: "index_social_bookmarks_on_social_post_id_and_user_id", unique: true
    t.index ["social_post_id"], name: "index_social_bookmarks_on_social_post_id"
    t.index ["user_id", "created_at"], name: "index_social_bookmarks_on_user_id_and_created_at"
  end

  create_table "social_chats", force: :cascade do |t|
    t.string "blocked_by_user_id"
    t.datetime "created_at", null: false
    t.datetime "last_message_at"
    t.string "matrix_room_id"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.string "user_a_id", null: false
    t.string "user_b_id", null: false
    t.index ["matrix_room_id"], name: "index_social_chats_on_matrix_room_id", unique: true
    t.index ["user_a_id", "user_b_id"], name: "index_social_chats_on_user_a_id_and_user_b_id", unique: true
    t.index ["user_a_id"], name: "index_social_chats_on_user_a_id"
    t.index ["user_b_id"], name: "index_social_chats_on_user_b_id"
  end

  create_table "social_comment_likes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "social_comment_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["social_comment_id", "user_id"], name: "index_social_comment_likes_on_social_comment_id_and_user_id", unique: true
    t.index ["social_comment_id"], name: "index_social_comment_likes_on_social_comment_id"
    t.index ["user_id"], name: "index_social_comment_likes_on_user_id"
  end

  create_table "social_comments", force: :cascade do |t|
    t.string "author_user_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.bigint "parent_comment_id"
    t.bigint "social_post_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["author_user_id"], name: "index_social_comments_on_author_user_id"
    t.index ["parent_comment_id"], name: "index_social_comments_on_parent_comment_id"
    t.index ["social_post_id", "created_at"], name: "index_social_comments_on_social_post_id_and_created_at"
    t.index ["social_post_id"], name: "index_social_comments_on_social_post_id"
  end

  create_table "social_creator_profiles", force: :cascade do |t|
    t.string "avatar_url"
    t.text "bio"
    t.string "commerce_storefront_id"
    t.datetime "created_at", null: false
    t.string "display_name"
    t.integer "follower_count", default: 0, null: false
    t.integer "following_count", default: 0, null: false
    t.string "handle", null: false
    t.integer "post_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.boolean "verified", default: false, null: false
    t.index ["handle"], name: "index_social_creator_profiles_on_handle", unique: true
    t.index ["user_id"], name: "index_social_creator_profiles_on_user_id", unique: true
  end

  create_table "social_follows", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "creator_user_id", null: false
    t.string "follower_user_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_user_id"], name: "index_social_follows_on_creator_user_id"
    t.index ["follower_user_id", "creator_user_id"], name: "index_social_follows_on_follower_user_id_and_creator_user_id", unique: true
  end

  create_table "social_likes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "social_post_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["social_post_id", "user_id"], name: "index_social_likes_on_social_post_id_and_user_id", unique: true
    t.index ["social_post_id"], name: "index_social_likes_on_social_post_id"
  end

  create_table "social_posts", force: :cascade do |t|
    t.text "caption"
    t.integer "comment_count", default: 0, null: false
    t.json "commerce_refs", default: [], null: false
    t.string "content_type", default: "video", null: false
    t.datetime "created_at", null: false
    t.string "creator_user_id", null: false
    t.datetime "deleted_at"
    t.integer "duration_seconds"
    t.integer "height"
    t.string "hls_master_url"
    t.integer "like_count", default: 0, null: false
    t.string "media_upload_id", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "moderation_status", default: "pending", null: false
    t.string "playback_url"
    t.string "post_id", null: false
    t.datetime "published_at"
    t.integer "share_count", default: 0, null: false
    t.string "status", default: "processing", null: false
    t.string "thumbnail_url"
    t.text "transcode_error"
    t.string "transcode_status", default: "pending"
    t.datetime "updated_at", null: false
    t.json "variants", default: [], null: false
    t.integer "view_count", default: 0, null: false
    t.string "visibility", default: "public", null: false
    t.integer "width"
    t.index ["content_type"], name: "index_social_posts_on_content_type"
    t.index ["creator_user_id", "created_at"], name: "index_social_posts_on_creator_user_id_and_created_at"
    t.index ["post_id"], name: "index_social_posts_on_post_id", unique: true
    t.index ["status", "moderation_status", "visibility"], name: "index_social_videos_feed_eligibility"
  end

  create_table "social_reports", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "details"
    t.jsonb "metadata", default: {}, null: false
    t.string "reason", null: false
    t.string "reporter_user_id", null: false
    t.bigint "social_post_id", null: false
    t.string "status", default: "open", null: false
    t.datetime "updated_at", null: false
    t.index ["social_post_id", "reporter_user_id"], name: "index_social_reports_on_social_post_id_and_reporter_user_id", unique: true
    t.index ["social_post_id"], name: "index_social_reports_on_social_post_id"
    t.index ["status"], name: "index_social_reports_on_status"
  end

  create_table "social_shares", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "room_id"
    t.bigint "social_post_id", null: false
    t.string "target", default: "link", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["social_post_id", "created_at"], name: "index_social_shares_on_social_post_id_and_created_at"
    t.index ["social_post_id"], name: "index_social_shares_on_social_post_id"
    t.index ["user_id", "created_at"], name: "index_social_shares_on_user_id_and_created_at"
  end

  create_table "social_stories", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "background_color"
    t.text "caption"
    t.datetime "created_at", null: false
    t.string "creator_user_id", null: false
    t.integer "duration_seconds"
    t.datetime "expires_at", null: false
    t.string "media_type", default: "image", null: false
    t.string "media_url"
    t.jsonb "metadata", default: {}, null: false
    t.string "status", default: "active", null: false
    t.string "story_id", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_user_id", "status", "expires_at"], name: "idx_social_stories_creator_active"
    t.index ["creator_user_id"], name: "index_social_stories_on_creator_user_id"
    t.index ["status", "expires_at"], name: "index_social_stories_on_status_and_expires_at"
    t.index ["story_id"], name: "index_social_stories_on_story_id", unique: true
  end

  create_table "social_story_views", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "social_story_id", null: false
    t.datetime "updated_at", null: false
    t.datetime "viewed_at", null: false
    t.string "viewer_user_id", null: false
    t.index ["social_story_id", "viewer_user_id"], name: "idx_social_story_views_unique", unique: true
    t.index ["social_story_id"], name: "index_social_story_views_on_social_story_id"
    t.index ["viewer_user_id"], name: "index_social_story_views_on_viewer_user_id"
  end

  create_table "social_views", force: :cascade do |t|
    t.boolean "completed", default: false, null: false
    t.datetime "created_at", null: false
    t.string "session_id", null: false
    t.bigint "social_post_id", null: false
    t.datetime "updated_at", null: false
    t.datetime "viewed_at", null: false
    t.string "viewer_user_id", null: false
    t.integer "watched_ms", default: 0, null: false
    t.index ["social_post_id", "viewer_user_id", "session_id"], name: "index_social_views_once_per_session", unique: true
    t.index ["social_post_id"], name: "index_social_views_on_social_post_id"
  end

  create_table "storage_entries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.string "key"
    t.string "miniapp_id"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.text "value"
    t.index ["user_id"], name: "index_storage_entries_on_user_id"
  end

  create_table "user_notification_rooms", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "matrix_room_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["user_id"], name: "index_user_notification_rooms_on_user_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin_mfa_enabled", default: false, null: false
    t.string "admin_mfa_secret"
    t.datetime "created_at", null: false
    t.boolean "discoverable_by_phone", default: false, null: false
    t.boolean "discoverable_by_username", default: true, null: false
    t.string "mas_user_id"
    t.string "matrix_homeserver"
    t.string "matrix_user_id"
    t.string "matrix_username"
    t.string "phone_e164"
    t.string "platform_role", default: "none", null: false
    t.integer "status"
    t.datetime "updated_at", null: false
    t.string "wallet_id"
    t.index ["mas_user_id"], name: "index_users_on_mas_user_id", unique: true
    t.index ["matrix_user_id"], name: "index_users_on_matrix_user_id"
    t.index ["phone_e164"], name: "index_users_on_phone_e164", unique: true, where: "phone_e164 IS NOT NULL"
  end

  create_table "webhook_deliveries", force: :cascade do |t|
    t.integer "attempts", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "delivered_at"
    t.string "event_id", null: false
    t.string "event_type", null: false
    t.text "last_error"
    t.datetime "next_attempt_at"
    t.jsonb "payload", default: {}, null: false
    t.integer "response_status"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.string "webhook_url", null: false
    t.index ["event_id"], name: "index_webhook_deliveries_on_event_id", unique: true
    t.index ["event_type"], name: "index_webhook_deliveries_on_event_type"
    t.index ["status", "next_attempt_at"], name: "index_webhook_deliveries_on_status_and_next_attempt_at"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_oauth_grants", "users"
  add_foreign_key "commerce_cart_items", "commerce_carts"
  add_foreign_key "commerce_cart_items", "commerce_skus"
  add_foreign_key "commerce_carts", "commerce_merchants"
  add_foreign_key "commerce_categories", "commerce_categories", column: "parent_id"
  add_foreign_key "commerce_change_orders", "commerce_orders"
  add_foreign_key "commerce_checkouts", "commerce_carts"
  add_foreign_key "commerce_checkouts", "commerce_merchants"
  add_foreign_key "commerce_dispute_evidence", "commerce_disputes"
  add_foreign_key "commerce_disputes", "commerce_orders"
  add_foreign_key "commerce_fulfillment_events", "commerce_fulfillments"
  add_foreign_key "commerce_fulfillments", "commerce_orders"
  add_foreign_key "commerce_order_items", "commerce_orders"
  add_foreign_key "commerce_orders", "commerce_merchants"
  add_foreign_key "commerce_payouts", "commerce_merchants"
  add_foreign_key "commerce_pickup_codes", "commerce_fulfillments"
  add_foreign_key "commerce_procurements", "commerce_order_items"
  add_foreign_key "commerce_procurements", "commerce_orders"
  add_foreign_key "commerce_product_shippings", "commerce_products"
  add_foreign_key "commerce_product_shippings", "commerce_shipping_profiles"
  add_foreign_key "commerce_products", "commerce_merchants"
  add_foreign_key "commerce_products", "commerce_storefronts"
  add_foreign_key "commerce_promotions", "commerce_merchants"
  add_foreign_key "commerce_reviews", "commerce_merchants"
  add_foreign_key "commerce_reviews", "commerce_orders"
  add_foreign_key "commerce_reviews", "commerce_products"
  add_foreign_key "commerce_service_milestones", "commerce_orders"
  add_foreign_key "commerce_shipping_profiles", "commerce_merchants"
  add_foreign_key "commerce_skus", "commerce_products"
  add_foreign_key "commerce_storefronts", "commerce_merchants"
  add_foreign_key "commerce_warehouses", "commerce_merchants"
  add_foreign_key "incognito_aliases", "users"
  add_foreign_key "mfa_methods", "users"
  add_foreign_key "miniapp_installations", "mini_apps"
  add_foreign_key "miniapp_installations", "users"
  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id"
  add_foreign_key "social_bookmarks", "social_posts"
  add_foreign_key "social_comments", "social_comments", column: "parent_comment_id"
  add_foreign_key "social_comments", "social_posts"
  add_foreign_key "social_likes", "social_posts"
  add_foreign_key "social_reports", "social_posts"
  add_foreign_key "social_shares", "social_posts"
  add_foreign_key "social_story_views", "social_stories"
  add_foreign_key "social_views", "social_posts"
  add_foreign_key "storage_entries", "users"
end
