# frozen_string_literal: true

require "date"

class FakeGitHubGraphQLClient
  attr_reader :windows_queried

  def initialize(commits_by_day:, max_repositories: 100)
    @commits_by_day = commits_by_day
    @max_repositories = max_repositories
    @windows_queried = []
  end

  def query(_query, variables)
    collection = if variables.key?("from")
      window(
        Date.parse(variables.fetch("from")),
        Date.parse(variables.fetch("to")),
      )
    else
      { "contributionYears" => @commits_by_day.keys.map(&:year).uniq }
    end

    { "user" => { "contributionsCollection" => collection } }
  end

  private

  def window(first_day, last_day)
    @windows_queried << [first_day, last_day]
    commit_counts = Hash.new(0)

    @commits_by_day.each do |day, commit_counts_on_day|
      next unless day.between?(first_day, last_day)

      commit_counts_on_day.each do |full_name, commit_count|
        commit_counts[full_name] += commit_count
      end
    end

    {
      "totalRepositoriesWithContributedCommits" => commit_counts.length,
      "commitContributionsByRepository" =>
        commit_counts.first(@max_repositories).map do |full_name, count|
          owner, name = full_name.split("/")
          {
            "repository" => {
              "name" => name,
              "owner" => { "login" => owner },
              "url" => "https://github.com/#{full_name}",
            },
            "contributions" => { "totalCount" => count },
          }
        end,
    }
  end
end
