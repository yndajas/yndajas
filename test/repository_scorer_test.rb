# frozen_string_literal: true

require "test_helper"
require "date"
require "repository_scorer"

describe RepositoryScorer do
  describe "#score" do
    def score(commit_counts_by_month)
      RepositoryScorer.new(today: Date.new(2024, 12, 15))
        .score("commit_counts_by_month" => commit_counts_by_month)
    end

    it "counts this month's commits at full weight" do
      assert_in_delta 3.0, score("2024-12" => 3)
    end

    it "halves a commit's weight for every year of its age" do
      assert_in_delta 2.0, score("2023-12" => 4)
      assert_in_delta 1.0, score("2022-12" => 4)
    end

    it "measures age in months" do
      assert_in_delta 0.5**0.5, score("2024-06" => 1)
    end

    it "sums the weighted commits across months" do
      assert_in_delta 2.0, score("2024-12" => 1, "2023-12" => 2)
    end
  end
end
