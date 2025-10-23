class CreateJobResults < ActiveRecord::Migration[7.0]
  def change
    create_table :job_results do |t|
      t.string :uid
      t.integer :status
      t.text :result
      t.text :errors
      t.text :words
      t.string :error_message

      t.timestamps
    end
  end
end
