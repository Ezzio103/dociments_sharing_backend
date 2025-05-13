class AddCountersToDocuments < ActiveRecord::Migration[8.0]
  def change
    add_column :documents, :views_count, :integer, default: 0
    add_column :documents, :downloads_count, :integer, default: 0
  end
end