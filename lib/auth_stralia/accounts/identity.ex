defmodule AuthStralia.Accounts.Identity do
  @moduledoc """
  Identity schema representing authentication providers linked to a user.

  Supports multiple authentication methods:
  - `local`: Email/password authentication
  - `google`: Google OAuth
  - `github`: GitHub OAuth
  - `passkey`: WebAuthn/FIDO2 passkeys
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias AuthStralia.Accounts.User

  @type provider :: :local | :google | :github | :passkey
  @type t :: %__MODULE__{
          id: binary(),
          provider: provider(),
          provider_user_id: String.t(),
          provider_data: map(),
          user_id: binary(),
          user: User.t() | Ecto.Association.NotLoaded.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  @providers [:local, :google, :github, :passkey]

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "identities" do
    field :provider, Ecto.Enum, values: @providers
    field :provider_user_id, :string
    field :provider_data, :map, default: %{}

    belongs_to :user, User

    timestamps(type: :utc_datetime)
  end

  @doc """
  Changeset for creating a new identity.

  ## Examples

      iex> changeset(%Identity{}, %{
      ...>   provider: :local,
      ...>   provider_user_id: "user@example.com",
      ...>   user_id: "123"
      ...> })
      %Ecto.Changeset{valid?: true}
  """
  @spec changeset(t() | Ecto.Changeset.t(), map()) :: Ecto.Changeset.t()
  def changeset(identity, attrs) do
    identity
    |> cast(attrs, [:provider, :provider_user_id, :provider_data, :user_id])
    |> validate_required([:provider, :provider_user_id, :user_id])
    |> validate_inclusion(:provider, @providers)
    |> foreign_key_constraint(:user_id)
    |> unsafe_validate_unique([:provider, :provider_user_id], AuthStralia.Repo)
    |> unique_constraint([:provider, :provider_user_id],
      name: :identities_provider_provider_user_id_index
    )
  end

  @doc """
  Returns the list of supported authentication providers.
  """
  @spec providers() :: [provider()]
  def providers, do: @providers
end
