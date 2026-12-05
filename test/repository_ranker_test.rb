# frozen_string_literal: true

require "test_helper"
require "repository_ranker"

describe RepositoryRanker do
  def repository(full_name, commit_counts_by_year)
    owner, name = full_name.split("/")
    {
      "org" => owner,
      "name" => name,
      "commit_counts_by_year" => commit_counts_by_year,
    }
  end

  def full_names(repositories)
    repositories.map do |repository|
      "#{repository['org']}/#{repository['name']}"
    end
  end

  describe "#rank" do
    it "orders by the latest year's commits, then earlier years'" do
      repositories = [
        repository("yndajas/older", "2023" => 10),
        repository("yndajas/recent", "2024" => 2),
        repository("yndajas/steady", "2023" => 1, "2024" => 2),
      ]

      assert_equal(
        ["yndajas/steady", "yndajas/recent", "yndajas/older"],
        full_names(RepositoryRanker.new.rank(repositories)),
      )
    end

    it "orders by owner, then name when commit counts match" do
      repositories = [
        repository("yndajas/b", "2024" => 1),
        repository("yndajas/a", "2024" => 1),
        repository("dxw/c", "2024" => 1),
      ]

      assert_equal(
        ["dxw/c", "yndajas/a", "yndajas/b"],
        full_names(RepositoryRanker.new.rank(repositories)),
      )
    end
  end
end
