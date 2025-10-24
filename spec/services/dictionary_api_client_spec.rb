require 'rails_helper'

RSpec.describe DictionaryApiClient do
  let(:client) { described_class.new }

  it 'parses 200' do
    stub_request(:get, %r{api\.dictionaryapi\.dev/.*/happy})
      .to_return(
        status: 200,
        body: <<~JSON,
        [
          {
            "meanings":[
              {
                "definitions":[
                  { "definition":"x", "synonyms":["joyful"], "antonyms":["sad"] }
                ],
                "synonyms":["glad"],
                "antonyms":[]
              }
            ]
          }
        ]
        JSON
        headers: { 'Content-Type' => 'application/json' }
      )

    expect(client.fetch_counts('happy')).to eq({ definitions: 1, synonyms: 2, antonyms: 1 })
  end

  it 'raises NotFound on 404' do
    stub_request(:get, %r{api\.dictionaryapi\.dev/.*/zzz})
      .to_return(status: 404, body: '', headers: { 'Content-Type' => 'application/json' })
    expect { client.fetch_counts('zzz') }.to raise_error(DictionaryApiClient::NotFound)
  end
end
