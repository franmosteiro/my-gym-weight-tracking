# frozen_string_literal: true

namespace :db do
  desc "Write a consistent copy of the database into storage/backups"
  task backup: :environment do
    connection = ActiveRecord::Base.connection
    path = Rails.root.join("storage/backups/#{Time.current.strftime('%Y%m%d-%H%M%S')}.sqlite3")
    path.dirname.mkpath
    connection.execute("VACUUM INTO #{connection.quote(path.to_s)}")
    puts path
  end
end
