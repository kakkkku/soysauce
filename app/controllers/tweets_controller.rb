class TweetsController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :edit, :update, :destroy]
  before_action :correct_user, only: [:edit, :update, :destroy]
  
  def top
  end

  def index
    @tweets = Tweet.all
    search = params[:search]
      keyword = "%#{search}%"
      @tweets = @tweets.where(
        "name LIKE :q OR food LIKE :q OR time LIKE :q OR season LIKE :q OR cooking LIKE :q",
        q: keyword
      )
    
    if params[:tag_ids]
      @tweets = []
      params[:tag_ids].each do |key, value|      
        @tweets += Tag.find_by(name: key).tweets if value == "1"
      end
      @tweets.uniq!
    end

    if params[:tag]
      Tag.create(name: params[:tag])
    end
     @rank_tweets = Tweet.all.sort {|a,b| b.liked_users.count <=> a.liked_users.count}
  end

  def show
    @tweet = Tweet.find(params[:id])
    @comment = Comment.new
    @comments = @tweet.comments.includes(:user).order(created_at: :desc)
  end

  def edit
    @tweet = Tweet.find(params[:id])
  end

  def update
    tweet = Tweet.find(params[:id])
    if tweet.update(tweet_params)
      redirect_to :action => "show", :id => tweet.id
    else
      redirect_to :action => "new"
    end
  end

  def new
    @tweet = Tweet.new
  end

  def create
    @tweet = current_user.tweets.new(tweet_params)
    if @tweet.save
      redirect_to tweets_path
    else
      render :new
    end
  end
  
  def destroy
    @tweet.destroy
    redirect_to tweets_path, notice: '削除が完了しました'
  end

  private

  def tweet_params
    params.require(:tweet).permit(:name, :food, :time, :season, :cooking, :point, :image, tag_ids: [])
  end
  
  def correct_user
    @tweet = current_user.tweets.find_by(id: params[:id])
    redirect_to tweets_path, alert: '権限がありません' if @tweet.nil?
  end
end
