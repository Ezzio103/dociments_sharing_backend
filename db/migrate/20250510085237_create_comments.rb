class CreateComments < ActiveRecord::Migration[8.0]
  def change
    create_table :comments do |t|
      t.text :content
      t.references :user, null: false, foreign_key: true
      t.integer :commentable_id
      t.string :commentable_type
      t.integer :parent_id

      t.timestamps
    end

        # thêm index cho các trường tìm kiếm thường xuyên
        add_index :comments, [:commentable_type, :commentable_id]
        add_index :comments, :parent_id
  end
end
