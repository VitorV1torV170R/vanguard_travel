class ChangePaxesIndexToAgencyAndCpf < ActiveRecord::Migration[8.0]
  def up
    # Normalize existing cpf values to digits-only to match new model behaviour
    if column_exists?(:paxes, :cpf)
      execute "UPDATE paxes SET cpf = regexp_replace(coalesce(cpf, ''),'\\\D','','g')"
    end

    # Remove old unique index on cpf if present
    if index_exists?(:paxes, :cpf, name: 'index_paxes_on_cpf_unique')
      remove_index :paxes, name: 'index_paxes_on_cpf_unique'
    end

    # Add composite unique index on agency_id + cpf
    unless index_exists?(:paxes, [:agency_id, :cpf], name: 'index_paxes_on_agency_id_and_cpf_unique')
      add_index :paxes, [:agency_id, :cpf], unique: true, name: 'index_paxes_on_agency_id_and_cpf_unique'
    end
  end

  def down
    # Remove composite index
    if index_exists?(:paxes, [:agency_id, :cpf], name: 'index_paxes_on_agency_id_and_cpf_unique')
      remove_index :paxes, name: 'index_paxes_on_agency_id_and_cpf_unique'
    end

    # Recreate previous unique index on cpf
    unless index_exists?(:paxes, :cpf, name: 'index_paxes_on_cpf_unique')
      add_index :paxes, :cpf, unique: true, name: 'index_paxes_on_cpf_unique'
    end
  end
end
