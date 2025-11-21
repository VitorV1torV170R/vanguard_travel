class AddUniqueIndexToPaxesCpf < ActiveRecord::Migration[8.0]
  def change
    # normalize: ensure column exists
    unless column_exists?(:paxes, :cpf)
      add_column :paxes, :cpf, :string
    end

    # create unique index if not present
    unless index_exists?(:paxes, :cpf, unique: true)
      add_index :paxes, :cpf, unique: true, name: 'index_paxes_on_cpf_unique'
    end
  end
end
