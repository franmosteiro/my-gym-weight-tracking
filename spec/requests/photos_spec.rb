# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Photos" do
  let(:jpeg) { "#{WorkoutPhoto::JPEG_SIGNATURE}board".b }

  def upload(bytes)
    Rack::Test::UploadedFile.new(StringIO.new(bytes), "image/jpeg", true, original_filename: "clase.jpg")
  end

  def plan_workout(photo:)
    post(workouts_path, params: { workout: { date: Date.current, photo: upload(photo) } })
  end

  it "keeps the photo with its workout" do
    plan_workout(photo: jpeg)
    get(workout_photo_path(Workout.sole))

    expect(response.media_type).to eq("image/jpeg")
    expect(response.body.b).to eq(jpeg)
  end

  it "replaces the photo of a workout" do
    plan_workout(photo: jpeg)
    patch(workout_path(Workout.sole), params: { workout: { date: Date.current, photo: upload("#{jpeg}!") } })

    expect(WorkoutPhoto.sole.data).to eq("#{jpeg}!".b)
  end

  it "keeps the photo when the workout is edited without a new one" do
    plan_workout(photo: jpeg)
    patch(workout_path(Workout.sole), params: { workout: { date: Date.current, notes: "Sin foto nueva" } })

    expect(WorkoutPhoto.sole.data).to eq(jpeg)
  end

  it "deletes the photo with its workout" do
    plan_workout(photo: jpeg)

    expect { delete(workout_path(Workout.sole)) }.to change(WorkoutPhoto, :count).to(0)
  end

  it "refuses photos that are too big or not a JPEG" do
    [jpeg.ljust(WorkoutPhoto::MAX_SIZE + 1), "<svg></svg>"].each do |photo|
      plan_workout(photo:)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Foto debe ser un JPEG de menos de 1 MB")
    end
    expect(Workout.count).to eq(0)
  end
end
