class CreateTweets < ActiveRecord::Migration[7.1]
  def change
    create_table :tweets do |t|
      t.string :name
      t.text :food
      t.string :time
      t.string :season
      t.text :cooking
      t.text :point
      t.string :image

      t.timestamps
    end
  end
end

