class DataController < ApplicationController
  def show = render(json: Snapshot.to_h)
end
