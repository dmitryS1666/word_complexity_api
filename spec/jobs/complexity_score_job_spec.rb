require 'rails_helper'

RSpec.describe ComplexityScoreJob, type: :job do
  let(:job_result) { create(:job_result, words: %w[happy zzz]) }

  before do
    stub_request(:get, %r{api\.dictionaryapi\.dev/.*/happy})
      .to_return(
        status: 200,
        body: <<~JSON,
        [
          {
            "meanings":[
              {
                "definitions":[{"definition":"x"}],
                "synonyms":["glad"],
                "antonyms":[]
              }
            ]
          }
        ]
        JSON
        headers: { 'Content-Type' => 'application/json' }
      )

    stub_request(:get, %r{api\.dictionaryapi\.dev/.*/zzz})
      .to_return(status: 404, body: '', headers: { 'Content-Type' => 'application/json' })
  end

  it 'fills result and errors and completes' do
    described_class.perform_now(job_result.uid)
    job_result.reload
    expect(job_result).to be_completed
    expect(job_result.result['happy']).to eq(1.0)
    expect(job_result.errors_map['zzz']).to eq('not_found')
  end
end
