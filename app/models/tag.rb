class Tag < ApplicationRecord
  has_many :tweet_tag_relations, dependent: :destroy
  has_many :tweets, through: :tweet_tag_relations

  before_validation :normalize_name

  validates :name, presence: true, length: { maximum: 50 },
                   uniqueness: { case_sensitive: false } 

  private
  def normalize_name
    self.name = name.to_s.strip 
  end
end