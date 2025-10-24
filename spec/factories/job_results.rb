FactoryBot.define do
  factory :job_result do
    uid { SecureRandom.uuid }
    status { :pending }
    words { %w[happy sad] }
    result { {} }
    errors_map { {} }
  end
end