class ProgressEntry < ApplicationRecord
  # Associations
  belongs_to :challenge
  belongs_to :user

  # Validations
  validates :entry_date, presence: true
  validates :points, presence: true, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 10000,
    message: "must be a whole number between 0 and 10,000"
  }
  validate :entry_date_not_in_future
  validate :entry_date_within_challenge_period

  # Callbacks
  before_validation :set_default_entry_date, on: :create
  after_save :update_participant_points
  after_destroy :update_participant_points

  private

  def set_default_entry_date
    self.entry_date ||= Time.current
  end

  def update_participant_points
    participant = ChallengeParticipant.find_by(challenge_id: challenge_id, user_id: user_id)
    participant&.update_points!
  end

  def entry_date_not_in_future
    return if entry_date.blank?

    if entry_date > Time.current
      errors.add(:entry_date, "cannot be in the future")
    end
  end

  def entry_date_within_challenge_period
    return if entry_date.blank? || challenge.blank?

    if entry_date < challenge.start_date
      errors.add(:entry_date, "cannot be before the challenge start date")
    elsif entry_date > challenge.end_date
      errors.add(:entry_date, "cannot be after the challenge end date")
    end
  end
end
