# frozen_string_literal: true

class RepositoryScorer
  # How much a year's commits count relative to the following year's. See
  # docs/adr/0001-rank-repositories-by-decayed-commit-counts.md
  YEARLY_COMMIT_WEIGHT_MULTIPLIER = 0.5

  def initialize(today:)
    @today = today
  end

  def score(repository)
    repository.fetch("commit_counts_by_month").sum do |month, commit_count|
      commit_count * commit_weight(month)
    end
  end

  private

  def commit_weight(month)
    YEARLY_COMMIT_WEIGHT_MULTIPLIER**(months_ago(month) / 12.0)
  end

  def months_ago(month)
    year, month_number = month.split("-").map(&:to_i)
    ((@today.year - year) * 12) + @today.month - month_number
  end
end
