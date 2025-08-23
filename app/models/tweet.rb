class Tweet < ApplicationRecord
  belongs_to :user

  mount_uploader :image, ImageUploader

  has_many :likes, dependent: :destroy
  has_many :liked_users, through: :likes, source: :user
  has_many :comments, dependent: :destroy

  has_many :tweet_tag_relations, dependent: :destroy
  has_many :tags, through: :tweet_tag_relations

  has_many :ingredients, -> { order(:position, :id) }, dependent: :destroy
  has_many :steps,       -> { order(:position, :id) }, dependent: :destroy

  accepts_nested_attributes_for :ingredients, allow_destroy: true, reject_if: :all_blank
  accepts_nested_attributes_for :steps,       allow_destroy: true, reject_if: :all_blank

  validates :name,    presence: true, length: { maximum: 80 }
  validates :time,    length: { maximum: 20 }, allow_blank: true
  validates :season,  length: { maximum: 20 }, allow_blank: true
  validates :point,   length: { maximum: 500 }, allow_blank: true
  validates :cooking, length: { maximum: 5000 }, allow_blank: true

  scope :includes_for_index, -> { includes(:user, :likes, :tags) }

  scope :ranked_by_likes, -> {
    left_joins(:likes)
      .group('tweets.id')
      .order(Arel.sql('COUNT(likes.id) DESC, MAX(tweets.created_at) DESC'))
  }

  def self.search_keyword(q)
    return all if q.blank?
    where(
      'name LIKE :q OR food LIKE :q OR time LIKE :q OR season LIKE :q OR cooking LIKE :q',
      q: "%#{q}%"
    )
  end

  delegate :display_name, to: :user, prefix: true, allow_nil: true
end