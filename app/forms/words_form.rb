class WordsForm
  include ActiveModel::Model

  attr_accessor :words

  validates :words, presence: true
  validate :words_must_be_array_of_strings
  validate :words_cannot_be_empty_after_sanitize

  def sanitized_words
    Array(words).select { |w| w.is_a?(String) }
                .map    { |w| w.strip.downcase }
                .reject(&:blank?)
  end

  private

  def words_must_be_array_of_strings
    errors.add(:words, 'must be an array of strings') unless words.is_a?(Array)
  end

  def words_cannot_be_empty_after_sanitize
    errors.add(:words, 'cannot be empty') if sanitized_words.empty?
  end
end
