# frozen_string_literal: true

# Discover stories reuse the social story lifecycle, storage and JSON
# serializer. Public payloads only expose creator handles and avatars.
class Api::V1::Discover::StoriesController < Api::V1::Social::StoriesController
  def reply
    require_scope("social:engage")
    render json: {
      error: "replies_not_available",
      message: "Story replies require the alias inbox transport."
    }, status: :service_unavailable
  end
end