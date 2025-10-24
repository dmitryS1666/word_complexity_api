module Api
  module V1
    class ComplexityScoresController < ActionController::API
      # POST /api/v1/complexity_scores
      # Body: ["happy","sad"] ИЛИ { "words": [...] }
      def create
        words = extract_words
        form  = WordsForm.new(words: words)

        unless form.valid?
          return render json: { message: 'Invalid payload', errors: form.errors }, status: :bad_request
        end

        job = JobResult.create!(words: form.sanitized_words, status: :pending)
        ComplexityScoreJob.perform_later(job.uid)

        render json: { job_id: job.uid }, status: :accepted
      rescue JSON::ParserError
        render json: { message: 'Invalid JSON' }, status: :bad_request
      end

      # GET /api/v1/complexity_scores/:id
      def show
        job = JobResult.find_by(uid: params[:id])
        return render json: { message: 'Job not found' }, status: :not_found unless job

        payload = { status: job.status }
        if job.completed?
          payload[:result] = job.result
          payload[:errors] = job.errors_map
        elsif job.failed?
          payload[:error_message] = job.error_message
        end

        render json: payload, status: :ok
      end

      private

      def extract_words
        if request.content_type&.include?('json')
          raw = request.raw_post.presence || '{}'
          data = JSON.parse(raw)
          return data if data.is_a?(Array)
          return data['words'] if data.is_a?(Hash)
          nil
        else
          params[:words]
        end
      end
    end
  end
end
