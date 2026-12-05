# frozen_string_literal: true

require "test_helper"
require "repository_fetcher"
require "repository_ranker"
require "support/fake_github_graphql_client"

describe "Fetching and ranking repositories" do
  it "orders the fetched repositories by rank" do
    client = FakeGitHubGraphQLClient.new(
      commits_by_day: {
        Date.new(2023, 6, 1) => {
          "yndajas/older" => 10,
          "yndajas/steady" => 1,
        },
        Date.new(2024, 6, 1) => {
          "yndajas/recent" => 2,
          "yndajas/steady" => 2,
        },
      },
    )
    repositories = RepositoryFetcher.new(
      login: "yndajas",
      client:,
      today: Date.new(2024, 12, 31),
    ).fetch
    ranked_repositories = RepositoryRanker.new.rank(repositories)
    ranked_full_names = ranked_repositories.map do |repository|
      "#{repository['org']}/#{repository['name']}"
    end

    assert_equal(
      ["yndajas/steady", "yndajas/recent", "yndajas/older"],
      ranked_full_names,
    )
  end
end
