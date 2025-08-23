class CreateSteps < ActiveRecord::Migration[7.1]
  def change
    create_table :steps do |t|
      t.references :tweet, null: false, foreign_key: true
      t.text :body
      t.integer :position

      t.timestamps
    end
  end
end
