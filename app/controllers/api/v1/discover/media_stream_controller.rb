# frozen_string_literal: true

# Anchored, cursorless media queue for the immersive Discover stream.
class Api::V1::Discover::MediaStreamController < Api::V1::Social::FeedController
  def show
    require_scope("social:read")

    media_type = params[:type].to_s == "photo" ? "photo" : "video"
    query = ::SocialPost.feedable.where(content_type: media_type)
    posts = query.order(published_at: :desc, created_at: :desc).limit(60).to_a

    anchor_id = params[:anchor_post_id].to_s
    if anchor_id.present?
      anchor = posts.find { |post| post.post_id == anchor_id } ||
               query.find_by(post_id: anchor_id)
      if anchor
        posts = [ anchor ] + posts.reject { |post| post.id == anchor.id }
      end
    end

    preload_creator_profiles(posts)
    preload_user_engagement(posts)
    render json: {
      items: posts.map { |post| post_json(post) },
      next_cursor: nil,
      has_more: false,
      media_type: media_type
    }
  end
end