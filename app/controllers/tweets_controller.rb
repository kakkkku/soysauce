class TweetsController < ApplicationController
  before_action :authenticate_user!, except: %i[top index show]
  before_action :set_tweet,        only: %i[show edit update destroy]
  before_action :authorize_owner!, only: %i[edit update destroy]

  def top; end

  def index
    @tweets = Tweet.includes(:user, :likes, :tags).order(created_at: :desc)

    if params[:search].present?
      q = "%#{params[:search]}%"
      @tweets = @tweets.where(
        "name LIKE :q OR food LIKE :q OR time LIKE :q OR season LIKE :q OR cooking LIKE :q",
        q: q
      )
    end

    if params[:tag_ids].present?
      selected =
        case params[:tag_ids]
        when ActionController::Parameters, Hash
          params[:tag_ids].select { |_k, v| v == "1" || v == "true" }.keys
        else
          Array(params[:tag_ids])
        end

      if selected.any?
        tags = Tag.where(name: selected).or(Tag.where(id: selected))
        @tweets = @tweets.joins(:tags).where(tags: { id: tags.select(:id) }).distinct
      end
    end

    if params[:tag].present?
      name = params[:tag].to_s.strip
      Tag.where('LOWER(name) = ?', name.downcase).first_or_create(name: name)
    end

    @rank_tweets =
      Tweet.left_joins(:likes)
           .group("tweets.id")
           .order(Arel.sql("COUNT(likes.id) DESC, MAX(tweets.created_at) DESC"))
           .limit(3)
           .includes(:user)
  end

  def show
    @comment  = Comment.new
    @comments = @tweet.comments.includes(:user).order(created_at: :desc)
  end

  def new
    @tweet = current_user.tweets.new
    3.times { @tweet.ingredients.build } # 3 行材料
    1.times { @tweet.steps.build }       # 1 个步骤
  end

  def create
    @tweet = current_user.tweets.new(tweet_params)
    if @tweet.save
      redirect_to tweets_path, notice: "投稿を作成しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @tweet.ingredients.build if @tweet.ingredients.empty?
    @tweet.steps.build       if @tweet.steps.empty?
  end

  def update
    if @tweet.update(tweet_params)
      redirect_to tweet_path, notice: "投稿を更新しました"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @tweet.destroy
    redirect_to tweets_path, notice: "削除が完了しました"
  end

  private

  def set_tweet
    @tweet = Tweet.find(params[:id])
  end

  def authorize_owner!
    return if @tweet.user_id == current_user&.id
    redirect_to tweets_path, alert: "権限がありません"
  end

  def tweet_params
    params.require(:tweet).permit(
      :name, :food, :time, :season, :cooking, :point, :image, :servings, # :servings 可选，没有就删掉
      tag_ids: [],
      ingredients_attributes: [:id, :name, :amount, :position, :_destroy],
      steps_attributes:       [:id, :body,  :position, :_destroy] # 以后接步骤图片再加 :photo
    )
  end
end