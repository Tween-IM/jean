Rails.application.routes.draw do
  get 'mini-app-packages/:app_id/:version', to: 'mini_app_packages#show', as: :mini_app_package,
    constraints: { version: /[^\/]+/ }, format: false
  # JWKS endpoint for TEP token verification (RFC 7517)
  get "/.well-known/jwks.json", to: "api/well_known/jwks#jwks"
  get "health/check"
  namespace :api do
    namespace :v1 do
      # Gift endpoints (TMCP Section 7.5)
      post "gifts/create"
      post "gifts/:gift_id/open", to: "gifts#open"

      # Storage endpoints (TMCP Section 10.3)
      get "storage", to: "storage#index"
      post "storage", to: "storage#create"
      get "storage/info", to: "storage#info"
      get "storage/:key", to: "storage#show"
      put "storage/:key", to: "storage#update"
      delete "storage/:key", to: "storage#destroy"
      post "storage/batch", to: "storage#batch"

        # Wallet endpoints
        get "wallet/balance", to: "wallet#balance"
        get "wallet/transactions", to: "wallet#transactions"
        get "wallet/verification", to: "wallet#verification"
        post "wallet/p2p/initiate", to: "wallet#initiate_p2p"
        post "wallet/p2p/:transfer_id/confirm", to: "wallet#confirm_p2p"
        post "wallet/p2p/:transfer_id/accept", to: "wallet#accept_p2p"
        post "wallet/p2p/:transfer_id/reject", to: "wallet#reject_p2p"
        get "wallet/resolve/:user_id", to: "wallet#resolve", constraints: { user_id: /@[^\/]+/ }
       post "wallet/resolve/batch", to: "wallet#resolve_batch"

        # External account endpoints (TMCP Protocol Section 6.5)
        post "wallet/external/link", to: "wallet#link_external_account"
        post "wallet/external/verify", to: "wallet#verify_external_account"

       # Payment endpoints (TMCP Section 7.3-7.4)
       post "payments/request", to: "payments#create"
       post "payments/:payment_id/authorize", to: "payments#authorize"
       post "payments/:payment_id/refund", to: "payments#refund"
       post "payments/:payment_id/mfa/challenge", to: "payments#mfa_challenge"
       post "payments/:payment_id/mfa/verify", to: "payments#mfa_verify"

          # OAuth endpoints (TMCP Protocol Section 4.2)
          get "oauth/authorize", to: "oauth#authorize"
          post "oauth/token", to: "oauth#token"
          post "oauth2/introspect", to: "oauth#introspect"
          post "oauth2/consent", to: "oauth#consent"
          get "oauth2/callback", to: "oauth#callback"

         # Device Authorization Grant (RFC 8628) - PROTO Section 4.3.2
         post "oauth2/device/authorization", to: "oauth/device_authorization#create"
         get "oauth2/device", to: "oauth/device_authorization#show"
         post "oauth2/device/token", to: "oauth/device_token#create"

        # Store endpoints (TMCP Protocol Section 16.6)
        get "store/categories", to: "store#categories"
        get "store/apps", to: "store#apps"
        get "store/apps/:miniapp_id", to: "store#show"
        post "store/apps/:miniapp_id/install", to: "store#install"
        delete "store/apps/:miniapp_id/install", to: "store#uninstall"

        # Client endpoints (TMCP Protocol Section 10.5, 16.8)
        get "capabilities", to: "client#capabilities"
        get "capabilities/:capability", to: "client#check_capability"
        post "client/bootstrap", to: "client#bootstrap"
        post "client/check-updates", to: "client#check_updates"
        post "client/bridge", to: "client_bridge#handle_method"

        namespace :discover do
          resource :feed, only: [ :show ], controller: :feed
          get "media_stream", to: "media_stream#show"
          resources :posts, only: [ :create ], controller: :posts
          get "profiles/:handle", to: "profiles#show"
          resources :stories, only: [ :index, :create ], controller: :stories do
            post :reply, on: :member
          end
        end

        namespace :social do
          resources :uploads, only: [ :create ]
          resources :bookmarks, only: [ :index ]
          resource :search, only: [ :show ], controller: :search
          resource :feed, only: [ :show ], controller: :feed

          resources :posts, only: [ :create, :show, :update, :destroy ] do
            resource :like, only: [ :create, :destroy ], controller: :likes
            resource :bookmark, only: [ :create, :destroy ], controller: :bookmarks
            resources :shares, only: [ :create ]
            resources :reports, only: [ :create ]
            resources :views, only: [ :create ]
            resources :comments, only: [ :index, :create ] do
              resource :like, only: [ :create, :destroy ], controller: :comment_likes
            end
            get :analytics, to: "analytics#show", as: :analytics
          end

          # DEPRECATED: /social/videos/* — redirect to posts
          get "videos/*path", to: redirect("/api/v1/social/posts/%{path}", status: 308)
          post "videos/*path", to: redirect("/api/v1/social/posts/%{path}", status: 308)
          patch "videos/*path", to: redirect("/api/v1/social/posts/%{path}", status: 308)
          delete "videos/*path", to: redirect("/api/v1/social/posts/%{path}", status: 308)

          get "following", to: "follows#following"
          resources :creators, only: [ :show, :update ], constraints: { id: /[@\w\.\-]+/ } do
            resource :follow, only: [ :create, :destroy ], controller: :follows
          end
          resources :stories, only: [ :index, :create, :destroy ], controller: :stories do
            post :view, on: :member
          end
          post "moderation/post_status", to: "moderation#update_post_status"
          post "moderation/bulk_update", to: "moderation#bulk_update"
          get "moderation/reports", to: "moderation#report_list"
          post "moderation/reports/:report_id/resolve", to: "moderation#resolve_report"
        end

        # Notification endpoints
        resources :notifications, only: [ :index ] do
          post :read, on: :member
          post :unread, on: :member
          collection do
            get :room
            post :mark_all_read
            get :unread_count
          end
        end

        # Phone contact sync
        post "contacts/sync", to: "social/contacts#sync"
        # Zero-leak contact discovery used by the Add Contact screen
        post "contacts/lookup", to: "contacts#lookup"

        # WhatsApp bridge pairing
        post "bridges/whatsapp/pair", to: "bridges#pair_whatsapp"
        get "bridges/whatsapp/status", to: "bridges#whatsapp_status"

        # Public incognito aliases
        get "incognito_aliases/check", to: "incognito_aliases#check"
        post "incognito_aliases", to: "incognito_aliases#create"

        # Privacy discovery flags
        get "privacy_settings", to: "privacy_settings#show"
        patch "privacy_settings", to: "privacy_settings#update"

        # Social chat endpoints (bot-relayed messaging)
        resources :chats, only: [ :index, :show, :create, :destroy ], controller: "social/chats" do
          member do
            post :block
            post :unblock
          end
        end

        namespace :commerce do
          resources :uploads, only: [ :create ]
          resources :merchants, only: [ :index, :create, :show, :update ] do
            collection do
              get :me
            end
          end
          resources :storefronts, only: [ :index, :create, :show, :update, :destroy ] do
            member do
              get :stats
            end
            collection do
              get "by-slug/:slug", to: "storefronts#by_slug"
            end
          end
          resources :products, only: [ :index, :show, :create, :update, :destroy ] do
            collection do
              get :featured
              get :trending
              get :search
            end
            resources :reviews, only: [ :create ], controller: "reviews"
          end
          resources :imports, only: [ :create ] do
            collection do
              post :lookup
            end
          end
          resources :carts, only: [ :create, :show ] do
            post :shipping_quotes, on: :member
            resources :items, only: [ :update, :destroy ], controller: :cart_items, param: :sku_id
          end
          resources :checkouts, only: [ :create, :show ] do
            member do
              post :authorize
              post :cancel
            end
            collection do
              post :callback
            end
          end
          resources :orders, only: [ :index, :show ] do
            member do
              post :cancel
              post :fund
              post :confirm_delivery
              post :mark_delivered
              post :service_submission
              post :issue_pickup_code
              post :confirm_pickup
              post :change_orders, to: "change_orders#create"
              get :change_orders, to: "change_orders#index"
              post :disputes, to: "disputes#create"
            end
            resource :fulfillment, only: [ :create ], controller: :fulfillments
            resources :refunds, only: [ :create ]
            resources :milestones, only: [ :index, :create ], controller: :milestones do
              member do
                post :submit
                post :accept
              end
            end
          end
          resources :offers, only: [] do
            member do
              post :counter
              post :accept
              post :decline
            end
          end
          resources :change_orders, only: [] do
            member do
              post :accept
            end
          end
          resources :disputes, only: [ :show ] do
            member do
              post :evidence
            end
          end
          resources :conversations, only: [ :index, :show, :update ] do
            member do
              get :messages
              post :messages
              post :read
              post :offer_dm
              post :accept_dm
              post :decline_dm
              get :payment_recipient
              post "payments/relay", to: "conversations#payment_relay"
              post "payments/relay_status", to: "conversations#payment_relay_status"
            end
            resources :offers, only: [ :index, :create ], controller: :offers
          end
          post "products/:product_id/contact", to: "conversations#create", as: :product_contact
          resources :payouts, only: [ :index, :create ]
          resources :categories, only: [ :index, :show ]
          resources :reviews, only: [ :index ] do
            member do
              post :helpful
            end
          end
          resources :warehouses, only: [ :index, :create, :update, :destroy ]
          resources :shipping_profiles, only: [ :index, :create, :update, :destroy ] do
            member do
              post :calculate
            end
          end
          get "discover", to: "discover#home"
          post "callbacks/tween_pay", to: "protected_commerce_callbacks#tween_pay"
          post "dev/notify_me", to: "offers#notify_me"
        end

        # Permission Revocation endpoints (TMCP Protocol Section 5.6)
        post "auth/revoke", to: "auth_revocation#create"
        delete "auth/revoke", to: "auth_revocation#user_revoke"
        post "auth/revoke/webhook", to: "auth_revocation#webhook"

        # Tween publishing studio. User submissions are reviewed before activation.
        namespace :developer do
          resources :mini_apps, only: [ :index, :create, :update, :destroy ], param: :miniapp_id
        end

        # Mini-App Registration endpoints (TMCP Protocol Section 9.1)
        post "mini-apps/register", to: "mini_app_registration#create"
        get "mini-apps/:miniapp_id", to: "mini_app_registration#show"
        patch "mini-apps/:miniapp_id", to: "mini_app_registration#update"
        post "mini-apps/:miniapp_id/submit", to: "mini_app_registration#submit_for_review"
        post "mini-apps/:miniapp_id/appeal", to: "mini_app_registration#appeal"
        get "mini-apps/:miniapp_id/status", to: "mini_app_registration#check_status"
        get "mini-apps/:miniapp_id/automated-review", to: "mini_app_registration#automated_review"

         # Room Member Wallet Status (TMCP Protocol Section 6.3.9)
         get "wallet/room/:room_id/members", to: "wallet#room_member_wallets", constraints: { room_id: /![^\/]+/ }
    end
  end
  use_doorkeeper

  # OAuth2 namespace aliases for backward compatibility
  # Supports both /oauth2/* and /api/v1/oauth/* paths
  scope "/oauth2" do
    get "authorize", to: "api/v1/oauth#authorize"
    post "token", to: "api/v1/oauth#token"
    post "introspect", to: "api/v1/oauth#introspect"
    post "consent", to: "api/v1/oauth#consent"
    get "callback", to: "api/v1/oauth#callback"
  end

  # Additional OAuth2 device endpoints
  scope "/oauth2/device" do
    post "authorization", to: "api/v1/oauth/device_authorization#create"
    get "/", to: "api/v1/oauth/device_authorization#show"
    post "token", to: "api/v1/oauth/device_token#create"
  end

    # Matrix Application Service endpoints (PROTO Section 3.1.2)
    scope "/_matrix/app/v1" do
      put "transactions/:txn_id", to: "matrix#transactions"
      post "transactions/:txn_id", to: "matrix#transactions"
      get "users/*user_id", to: "matrix#user", constraints: { user_id: /.*/ }
      get "rooms/*room_alias", to: "matrix#room", constraints: { room_alias: /.*/ }
      post "ping", to: "matrix#ping"
      get "thirdparty/location", to: "matrix#thirdparty_location"
      get "thirdparty/user", to: "matrix#thirdparty_user"
      get "thirdparty/location/:protocol", to: "matrix#thirdparty_location_protocol"
      get "thirdparty/user/:protocol", to: "matrix#thirdparty_user_protocol"
    end

    # Legacy fallback routes (Matrix AS spec requires these for backward compatibility)
    # See: https://spec.matrix.org/v1.11/application-service-api/
    put "/transactions/:txn_id", to: "matrix#transactions"
    get "/users/:user_id", to: "matrix#user"
    get "/rooms/:room_alias", to: "matrix#room"

   # Internal test endpoints (NOT FOR PRODUCTION USE)
   # These endpoints are for development/testing only and should be removed in production
   namespace :api do
     namespace :v1 do
       namespace :internal do
         post "matrix/invite_as_direct", to: "matrix#invite_as_direct"
         post "matrix/send_test_message", to: "matrix#send_test_message"
         post "matrix/payment_status", to: "/matrix#payment_status"
         post "matrix/payment_event", to: "/matrix#payment_event"
       end
     end
   end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # The dedicated staff hostname opens the same workspace as /admin.
  get "/", to: "admin/dashboard#index", constraints: ->(request) {
    request.host == ENV.fetch("ADMIN_HOST", "admin.tween.im")
  }

  # Admin routes
  get "admin/login", to: "admin/sessions#new", as: :admin_login
  post "admin/login", to: "admin/sessions#create"
  get "admin/mfa", to: "admin/sessions#mfa", as: :admin_mfa
  post "admin/mfa", to: "admin/sessions#verify_mfa"
  delete "admin/logout", to: "admin/sessions#destroy", as: :admin_logout

  # Tween ID (MAS) sign-in for platform staff: OIDC authorization code + PKCE.
  # The callback path is registered as a redirect URI on the MAS client.
  get "admin/auth/mas", to: "admin/mas_sessions#new", as: :admin_mas_login
  get "admin/auth/mas/administration", to: "admin/mas_sessions#connect", as: :admin_mas_connect
  get "admin/auth/mas/callback", to: "admin/mas_sessions#create", as: :admin_mas_callback

  namespace :admin do
    resource :card_pricing, only: [ :show, :update ], controller: :card_pricing
    post "card_pricing", to: "card_pricing#update"
    get "fees", to: "fees#index", as: :fees
    patch "fees/:id", to: "fees#update", as: :fee
    put "fees/:id", to: "fees#update"
    get "monitoring", to: "monitoring#index", as: :monitoring
    get "monitoring/queues/:queue", to: "monitoring#queue", as: :monitoring_queue
    get "activity", to: "activity#index", as: :activity
    get "workspace/:resource", to: "resources#index", as: :resource
    get "workspace/:resource/:id/evidence", to: "resources#evidence", as: :resource_evidence
    get "workspace/:resource/:id", to: "resources#show", as: :resource_record, constraints: { id: /[^\/]+/ }
    post "workspace/:resource/:id/commands", to: "resources#command", as: :resource_command, constraints: { id: /[^\/]+/ }
    get "dashboard", to: "dashboard#index", as: :dashboard
    get "mini-apps/:id/bundle", to: "mini_apps#bundle", as: :mini_app_bundle
    resources :mini_apps, only: [ :index, :show, :new, :create, :edit, :update, :destroy ], path: "mini-apps" do
      post :website_preview, on: :collection
      member do
        post :activate
        post :update
        patch :update
        put :update
        delete :destroy
        post :hard_delete
        delete :hard_delete
      end
    end
    resources :users, only: [ :index, :show, :edit, :update ] do
      post :identity_command, on: :member
    end

    # Commerce operations: the platform runs the storefronts it mirrors, so
    # orders, stores, listings, merchants and the category tree all need an
    # operator surface.
    resources :orders, only: [ :index, :show ] do
      member do
        post :transition
        post :refund
        post :fulfillment
        post :payment
      end
    end

    resources :storefronts, only: [ :index, :show, :update ] do
      member do
        post :enrich
        post :feature
      end
    end

    resources :products, only: [ :index, :show, :update ] do
      member do
        post :media
      end
      resources :skus, only: [ :update ]
    end

    # Sourcing: the platform sells the mirrored catalogue itself, so a paid
    # order is a purchase somebody has to make.
    resources :procurements, only: [ :index, :show ] do
      member do
        post :advance
      end
    end

    resources :merchants, only: [ :index, :show, :update ] do
      member do
        post :verify
        post :suspend
        post :reactivate
      end
    end

    resources :categories, only: [ :index, :show, :create, :update ] do
      collection do
        post :prune_empty
      end
    end
    resources :oauth_applications, only: [ :index, :show, :destroy ], path: "oauth-apps"

    # Externally-imported catalogs (Jumia/Konga scraper)
    get "imports", to: "imports#index", as: :imports
    post "imports/system-merchant", to: "imports#create_system_merchant", as: :import_system_merchant
    get "imports/storefronts", to: "imports#storefronts", as: :import_storefronts
    get "imports/storefronts/:id", to: "imports#show_storefront", as: :import_storefront
    patch "imports/storefronts/:id", to: "imports#update_storefront"
    get "imports/products", to: "imports#products", as: :import_products
    get "imports/products/:id", to: "imports#show_product", as: :import_product
    patch "imports/products/:id", to: "imports#update_product"
    patch "imports/reviews/:id", to: "imports#update_review", as: :import_review

    # Mini-app review workflow
    get "mini-app-reviews", to: "mini_app_reviews#index", as: :mini_app_reviews
    get "mini-app-reviews/:id", to: "mini_app_reviews#show", as: :mini_app_review
    post "mini-app-reviews/:id/approve", to: "mini_app_reviews#approve", as: :approve_mini_app_review
    post "mini-app-reviews/:id/reject", to: "mini_app_reviews#reject", as: :reject_mini_app_review
    post "mini-app-reviews/:id/request-changes", to: "mini_app_reviews#request_changes", as: :request_changes_mini_app_review
    post "mini-app-reviews/resolve-appeal", to: "mini_app_reviews#resolve_appeal", as: :resolve_mini_app_appeal
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
