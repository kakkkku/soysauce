class SetDefaultUserIdInTweets < ActiveRecord::Migration[7.1]
  def change
    Tweet.update_all(user_id: 1)
  end
end
