# frozen_string_literal: true

require "test_helper"
require "repository_fetcher"
require "repository_ranker"
require "support/fake_github_graphql_client"

describe "Fetching and ranking repositories" do
  it "orders the fetched repositories by rank" do
    client = FakeGitHubGraphQLClient.new(
      commits_by_day: {
        Date.new(2020, 12, 1) => {
          "yndajas/many-commits-four-years-ago" => 20,
        },
        Date.new(2023, 12, 1) => { "yndajas/few-commits-last-year" => 3 },
        Date.new(2024, 12, 1) => { "yndajas/one-commit-this-year" => 1 },
      },
    )
    today = Date.new(2024, 12, 31)
    repositories = RepositoryFetcher.new(login: "yndajas", client:, today:)
      .fetch
    ranked_repositories = RepositoryRanker.new(today:).rank(repositories)
    ranked_full_names = ranked_repositories.map do |repository|
      "#{repository['org']}/#{repository['name']}"
    end

    assert_equal(
      [
        "yndajas/few-commits-last-year",
        "yndajas/many-commits-four-years-ago",
        "yndajas/one-commit-this-year",
      ],
      ranked_full_names,
    )
  end
end
