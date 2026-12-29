# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Access" do
  before { ImportTrainingDataOperation.call }

  def with_password(password)
    ENV["APP_PASSWORD"] = password
    yield
  ensure
    ENV.delete("APP_PASSWORD")
  end

  def credentials(password)
    { "Authorization" => ActionController::HttpAuthentication::Basic.encode_credentials("me", password) }
  end

  it "only lets this computer in when there is no password" do
    get(root_path, env: { "REMOTE_ADDR" => "192.168.1.20" })
    expect(response).to have_http_status(:forbidden)

    get(root_path)
    expect(response).to have_http_status(:ok)
  end

  it "asks everyone for the password when there is one" do
    with_password("a-password") do
      get(root_path, headers: credentials("wrong"))
      expect(response).to have_http_status(:unauthorized)

      get(root_path, headers: credentials("a-password"))
      expect(response).to have_http_status(:ok)
    end
  end

  it "renders every page" do
    pages = [workouts_path, new_workout_path, exercises_path, new_mark_path, "/manifest.json", "/service-worker.js"]
    pages += Exercise.pluck(:slug).flat_map { |slug| [exercise_path(slug), edit_exercise_path(slug)] }

    statuses = pages.index_with { |page| get(page) }

    expect(statuses.values.uniq).to eq([200]), statuses.inspect
  end
end
