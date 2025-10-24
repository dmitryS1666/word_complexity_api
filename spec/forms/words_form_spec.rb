require 'rails_helper'

RSpec.describe WordsForm do
  it 'accepts array of strings and sanitizes' do
    form = described_class.new(words: [" Happy ", "", "SAD", 123])
    expect(form).to be_valid
    expect(form.sanitized_words).to eq(%w[happy sad])
  end

  it 'rejects non-array' do
    form = described_class.new(words: "happy")
    expect(form).not_to be_valid
  end

  it 'rejects empty after sanitize' do
    form = described_class.new(words: [" ", nil])
    expect(form).not_to be_valid
  end
end
