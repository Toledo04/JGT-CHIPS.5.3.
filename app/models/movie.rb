class Movie < ApplicationRecord
  def self.all_ratings
    ['G', 'PG', 'PG-13', 'R']
  end

  def self.with_ratings(ratings_list, sort_by = nil)
    relation = all
    if ratings_list.present?
      relation = relation.where("UPPER(rating) IN (?)", ratings_list.map(&:upcase))
    end

    if sort_by.present?
      relation.order(sort_by)
    else
      relation
    end
  end
end