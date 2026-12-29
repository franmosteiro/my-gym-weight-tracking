# frozen_string_literal: true

class PhotosController < ApplicationController
  def show
    photo = WorkoutPhoto.find_by!(workout_id: params[:workout_id])
    send_data(photo.data, type: "image/jpeg", disposition: :inline)
  end
end
