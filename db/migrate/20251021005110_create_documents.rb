class CreateDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :documents do |t|
      t.string :file_url
      t.string :document_type
      t.bigint :book_pax_id

      t.timestamps
    end
  end
end
