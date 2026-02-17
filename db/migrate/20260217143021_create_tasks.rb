class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.string :title, null: false, index: true
      t.text :description
      t.integer :status, default: 0, null: false  #0:pending 1:completed
      t.datetime :due_date, index: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :tasks, [:user_id, :status]
  end
end
