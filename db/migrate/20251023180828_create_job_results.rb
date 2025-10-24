class CreateJobResults < ActiveRecord::Migration[7.0]
  def change
    create_table :job_results do |t|
      t.string  :uid,    null: false
      t.integer :status, null: false, default: 0 # 0:pending,1:in_progress,2:completed,3:failed

      # JSON-храним как TEXT; преобразуем в модели через serialize
      t.text    :result
      t.text    :errors_map
      t.text    :words

      t.string  :error_message

      t.timestamps
    end

    add_index :job_results, :uid, unique: true
    add_index :job_results, :status
  end
end
