# frozen_string_literal: true

# Public alias profiles. The response intentionally contains no `user_id`,
# Matrix ID, phone, email or any other private-account column.
class Api::V1::Discover::ProfilesController < Api::V1::Social::BaseController
  def show
    handle = params[:handle].to_s.strip.delete_prefix("@").downcase
    alias_record = IncognitoAlias.find_by(handle: handle)
    return render json: { found: false }, status: :not_found unless alias_record

    profile = SocialCreatorProfile.find_by(user_id: alias_record.matrix_user_id)
    posts = SocialPost.feedable.where(creator_user_id: alias_record.matrix_user_id)
    pinned = posts.order(published_at: :desc, created_at: :desc).first

    render json: {
      found: true,
      handle: alias_record.handle,
      display_name: alias_record.display_name.presence || profile&.display_name,
      bio: profile&.bio,
      avatar_url: profile&.avatar_url,
      followers_count: profile&.follower_count || 0,
      following_count: profile&.following_count || 0,
      posts_count: posts.count,
      is_owner: @current_user.incognito_alias&.id == alias_record.id,
      pinned_post: pinned ? pinned_json(pinned) : nil
    }
  end

  private

  def pinned_json(post)
    {
      post_id: post.post_id,
      content_type: post.content_type,
      caption: post.caption,
      thumbnail_url: post.thumbnail_url,
      playback_url: post.playback_url,
      like_count: post.like_count,
      comment_count: post.comment_count,
      share_count: post.share_count,
      created_at: post.created_at
    }
  end
end