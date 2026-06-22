class EpisodeSyncJob < ApplicationJob
  queue_as :default

  def perform
    EpisodeSyncService.call
  end
end
