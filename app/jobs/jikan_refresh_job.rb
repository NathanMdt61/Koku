class JikanRefreshJob < ApplicationJob
  queue_as :default

  def perform
    JikanRefreshService.call
  end
end
