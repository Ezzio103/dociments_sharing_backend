class AddViewsCountToQuestions < ActiveRecord::Migration[8.0]
  def change
    add_column :questions, :views_count, :integer, default: 0
  end
end