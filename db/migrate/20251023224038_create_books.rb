class CreateBooks < ActiveRecord::Migration[8.0]
  def change
    create_table :books do |t|
      t.string :title
      t.string :area
      t.text :content
      t.text :url_cover
      t.text :url_pdf
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
