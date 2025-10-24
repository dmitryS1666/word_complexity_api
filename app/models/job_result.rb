class JobResult < ApplicationRecord
  enum status: { pending: 0, in_progress: 1, completed: 2, failed: 3 }

  before_validation :ensure_uid, on: :create

  serialize :result, JSON
  serialize :errors_map, JSON
  serialize :words,  JSON

  after_initialize do
    self.result     ||= {}
    self.errors_map ||= {}
    self.words      ||= []
  end

  validates :uid, presence: true
  validates :words, presence: true

  private
  def ensure_uid
    self.uid ||= SecureRandom.uuid
  end
end
