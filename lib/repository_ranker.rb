# frozen_string_literal: true

class RepositoryRanker
  def rank(repositories)
    years = repositories
      .flat_map { |repository| repository["commit_counts_by_year"].keys }
      .uniq.sort.reverse

    repositories.sort_by do |repository|
      counts_by_year = repository["commit_counts_by_year"]
      [
        *years.map { |year| -counts_by_year.fetch(year, 0) },
        repository["org"].downcase,
        repository["name"].downcase,
      ]
    end
  end
end
