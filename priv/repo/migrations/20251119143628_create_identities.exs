defmodule AuthStralia.Repo.Migrations.CreateIdentities do
  use Ecto.Migration

  def change do
    create table(:identities, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :provider, :string, null: false
      add :provider_user_id, :string, null: false
      add :provider_data, :map, default: %{}, null: false
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:identities, [:user_id])
    create unique_index(:identities, [:provider, :provider_user_id])
  end
end
