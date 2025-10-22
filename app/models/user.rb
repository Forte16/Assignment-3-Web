class User < ApplicationRecord
  has_secure_password

  # Associations
  has_many :created_challenges, class_name: "Challenge", foreign_key: "creator_id", dependent: :destroy
  has_many :challenge_participants, dependent: :destroy
  has_many :challenges, through: :challenge_participants
  has_many :progress_entries, dependent: :destroy
  has_many :user_badges, dependent: :destroy
  has_many :badges, through: :user_badges

  # Validations
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email address" },
            length: { maximum: 255 }
  validates :password, presence: true, length: { minimum: 6, maximum: 128 }, if: :password_required?
  validates :password_confirmation, presence: true, if: :password_required?

  private

  def password_required?
    password_digest.nil? || password.present?
  end
end
