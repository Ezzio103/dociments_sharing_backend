class CreateDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :documents do |t|
      t.string :title
      t.text :description
      t.string :document_type
      t.integer :year
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
