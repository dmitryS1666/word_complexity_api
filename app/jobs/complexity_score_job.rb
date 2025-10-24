class ComplexityScoreJob < ApplicationJob
  queue_as :default

  def perform(job_uid)
    job = JobResult.find_by!(uid: job_uid)
    job.update!(status: :in_progress)

    client = DictionaryApiClient.new
    result = {}
    err_map = {}

    job.words.each do |word|
      begin
        counts = client.fetch_counts(word)
        result[word] = ComplexityScoreCalculator.compute(**counts)
      rescue DictionaryApiClient::NotFound
        err_map[word] = 'not_found'
      rescue => e
        err_map[word] = e.message
      end
    end

    job.update!(status: :completed, result: result, errors_map: err_map)
  rescue => e
    job.update!(status: :failed, error_message: e.message) rescue nil
    raise
  end
end
