class RemoveOldIndexFromPaxes < ActiveRecord::Migration[8.0]
  def change
    if index_exists?(:paxes, :cpf, name: 'index_paxes_on_cpf')
      remove_index :paxes, name: 'index_paxes_on_cpf'
    end
  end
end
