class Challenge < ApplicationRecord
  # Associations
  belongs_to :creator, class_name: "User"
  has_many :challenge_participants, dependent: :destroy
  has_many :users, through: :challenge_participants
  has_many :progress_entries, dependent: :destroy

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :category, presence: true, inclusion: {
    in: %w[Fitness Running Cycling Strength\ Training Yoga Meditation Nutrition Weight\ Loss Habit\ Building Reading Wellness Health Other],
    message: "%{value} is not a valid category"
  }
  validates :start_date, presence: true
  validates :end_date, presence: true
  validate :end_date_after_start_date
  validate :start_date_not_too_far_in_past

  # Scopes
  scope :active, -> { where("start_date <= ? AND end_date >= ?", Time.current, Time.current) }
  scope :upcoming, -> { where("start_date > ?", Time.current) }
  scope :completed, -> { where("end_date < ?", Time.current) }
  scope :by_category, ->(category) { where(category: category) if category.present? }

  private

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?

    if end_date <= start_date
      errors.add(:end_date, "must be after the start date")
    end
  end

  def start_date_not_too_far_in_past
    return if start_date.blank?

    if start_date < 1.year.ago
      errors.add(:start_date, "cannot be more than 1 year in the past")
    end
  end
end
