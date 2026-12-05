# frozen_string_literal: true

require "test_helper"
require "repository_ranker"

class StubScorer
  def initialize(scores_by_full_name)
    @scores_by_full_name = scores_by_full_name
  end

  def score(repository)
    @scores_by_full_name.fetch("#{repository['org']}/#{repository['name']}")
  end
end

describe RepositoryRanker do
  def rank(scores_by_full_name)
    repositories = scores_by_full_name.keys.map do |full_name|
      owner, name = full_name.split("/")
      { "org" => owner, "name" => name }
    end

    RepositoryRanker.new(scorer: StubScorer.new(scores_by_full_name))
      .rank(repositories)
      .map { |repository| "#{repository['org']}/#{repository['name']}" }
  end

  describe "#rank" do
    it "orders by score, highest first" do
      assert_equal(
        ["yndajas/b", "yndajas/c", "yndajas/a"],
        rank("yndajas/a" => 1, "yndajas/b" => 3, "yndajas/c" => 2),
      )
    end

    it "orders by owner then name when scores match" do
      assert_equal(
        ["dxw/c", "yndajas/a", "yndajas/b"],
        rank("yndajas/b" => 1, "yndajas/a" => 1, "dxw/c" => 1),
      )
    end
  end
end
