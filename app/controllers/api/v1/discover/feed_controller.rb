# frozen_string_literal: true

# Discover is the public, alias-scoped surface of the social feed.
# It reuses the social feed query, ranking and redaction serializer so a
# public payload never contains the private Matrix user id.
class Api::V1::Discover::FeedController < Api::V1::Social::FeedController
  # `media` is part of the shared feed types; see Social::FeedController.
end