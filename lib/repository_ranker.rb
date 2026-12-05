# frozen_string_literal: true

require "date"
require_relative "repository_scorer"

class RepositoryRanker
  def initialize(today: Date.today, scorer: RepositoryScorer.new(today:))
    @scorer = scorer
  end

  def rank(repositories)
    repositories.sort_by do |repository|
      [
        -@scorer.score(repository),
        repository["org"].downcase,
        repository["name"].downcase,
      ]
    end
  end
end
