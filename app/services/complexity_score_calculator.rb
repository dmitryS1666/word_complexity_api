class ComplexityScoreCalculator
  def self.compute(definitions:, synonyms:, antonyms:)
    return 0.0 if definitions.to_i <= 0
    ((synonyms.to_i + antonyms.to_i).to_f / definitions.to_i).round(3)
  end
end
