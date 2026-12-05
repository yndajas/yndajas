# frozen_string_literal: true

require "test_helper"
require "repository_fetcher"
require "support/fake_github_graphql_client"

describe RepositoryFetcher do
  def fetch(client, today: Date.new(2024, 12, 31))
    RepositoryFetcher.new(login: "yndajas", client:, today:).fetch
  end

  def commit_counts_by_name(repositories)
    repositories.to_h do |repository|
      [repository["name"], repository["commit_count"]]
    end
  end

  describe "#fetch" do
    it "records each repository's org, name, and URL" do
      client = FakeGitHubGraphQLClient.new(
        commits_by_day: { Date.new(2024, 1, 10) => { "alphagov/signon" => 1 } },
      )

      assert_equal(
        {
          "org" => "alphagov",
          "name" => "signon",
          "url" => "https://github.com/alphagov/signon",
        },
        fetch(client).first.slice("org", "name", "url"),
      )
    end

    it "totals each repository's commits overall and per year" do
      client = FakeGitHubGraphQLClient.new(
        commits_by_day: {
          Date.new(2023, 11, 10) => { "alphagov/signon" => 4 },
          Date.new(2024, 1, 10) => { "alphagov/signon" => 2 },
          Date.new(2024, 3, 5) => { "alphagov/signon" => 3 },
        },
      )
      repository = fetch(client).first

      assert_equal 9, repository["commit_count"]
      assert_equal(
        { "2023" => 4, "2024" => 5 },
        repository["commit_counts_by_year"],
      )
    end

    it "totals each repository's commits per month" do
      client = FakeGitHubGraphQLClient.new(
        commits_by_day: {
          Date.new(2023, 11, 10) => { "alphagov/signon" => 4 },
          Date.new(2024, 1, 10) => { "alphagov/signon" => 2 },
          Date.new(2024, 1, 20) => { "alphagov/signon" => 3 },
        },
      )

      assert_equal(
        { "2023-11" => 4, "2024-01" => 5 },
        fetch(client).first["commit_counts_by_month"],
      )
    end

    it "tracks each repository's first and latest commit months" do
      client = FakeGitHubGraphQLClient.new(
        commits_by_day: {
          Date.new(2024, 1, 10) => { "alphagov/signon" => 1 },
          Date.new(2024, 3, 5) => { "alphagov/signon" => 1 },
        },
      )
      repository = fetch(client).first

      assert_equal "2024-01", repository["first_commit_month"]
      assert_equal "2024-03", repository["latest_commit_month"]
    end

    it "stops at the current month" do
      client = FakeGitHubGraphQLClient.new(
        commits_by_day: { Date.new(2024, 1, 10) => { "alphagov/signon" => 1 } },
      )

      fetch(client, today: Date.new(2024, 3, 15))

      assert_equal(
        [Date.new(2024, 3, 1), Date.new(2024, 3, 31)],
        client.windows_queried.last,
      )
    end

    describe "when a month has more repositories than one query returns" do
      it "counts every repository's commits" do
        client = FakeGitHubGraphQLClient.new(
          commits_by_day: {
            Date.new(2024, 3, 3) => { "alphagov/signon" => 2 },
            Date.new(2024, 3, 20) => { "alphagov/signon" => 3 },
            Date.new(2024, 3, 28) => { "dxw/towtruck" => 1 },
          },
          max_repositories: 1,
        )

        assert_equal(
          { "signon" => 5, "towtruck" => 1 },
          commit_counts_by_name(fetch(client)),
        )
      end
    end

    describe "when a day has more repositories than one query returns" do
      it "raises an error" do
        client = FakeGitHubGraphQLClient.new(
          commits_by_day: {
            Date.new(2024, 3, 3) => {
              "alphagov/signon" => 1,
              "dxw/towtruck" => 1,
            },
          },
          max_repositories: 1,
        )

        assert_raises(RepositoryFetcher::TooManyRepositoriesError) do
          fetch(client)
        end
      end
    end
  end
end
