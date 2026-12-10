# frozen_string_literal: true

# Discover posts use the social post pipeline. Alias attribution is resolved
# by the identity service before this controller is reached.
class Api::V1::Discover::PostsController < Api::V1::Social::PostsController
end