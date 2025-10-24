require 'rails_helper'

RSpec.describe ComplexityScoreCalculator do
  it { expect(described_class.compute(definitions: 0, synonyms: 2, antonyms: 1)).to eq(0.0) }
  it { expect(described_class.compute(definitions: 4, synonyms: 6, antonyms: 2)).to eq(2.0) }
end
