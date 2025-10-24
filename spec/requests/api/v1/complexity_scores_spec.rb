require 'rails_helper'

RSpec.describe "ComplexityScores API", type: :request do
  describe 'POST /api/v1/complexity_scores' do
    it 'enqueues job and returns job_id' do
      expect {
        post '/api/v1/complexity_scores',
          params: %w[happy sad].to_json,
          headers: { 'CONTENT_TYPE' => 'application/json' }
      }.to change(JobResult, :count).by(1)
      expect(response).to have_http_status(:accepted)
      expect(JSON.parse(response.body)['job_id']).to be_present
    end

    it 'rejects invalid json' do
      post '/api/v1/complexity_scores',
        params: '{',
        headers: { 'CONTENT_TYPE' => 'application/json' }
      expect(response).to have_http_status(:bad_request)
    end
  end

  describe 'GET /api/v1/complexity_scores/:id' do
    it '404 for unknown job' do
      get '/api/v1/complexity_scores/nope'
      expect(response).to have_http_status(:not_found)
    end
  end
end
