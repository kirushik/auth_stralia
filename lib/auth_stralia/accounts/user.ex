defmodule AuthStralia.Accounts.User do
  @moduledoc """
  User schema representing a registered user in the system.

  Users can authenticate through multiple identity providers (local password,
  OAuth, passkeys) which are managed through the `AuthStralia.Accounts.Identity` schema.
  """
  use Ecto.Schema
  import Ecto.Changeset

  alias AuthStralia.Accounts.Identity

  @type t :: %__MODULE__{
          id: binary(),
          email: String.t(),
          email_verified: boolean(),
          hashed_password: String.t() | nil,
          identities: [Identity.t()] | Ecto.Association.NotLoaded.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :email_verified, :boolean, default: false
    field :hashed_password, :string

    # Virtual field for password
    field :password, :string, virtual: true, redact: true

    has_many :identities, Identity

    timestamps(type: :utc_datetime)
  end

  @doc """
  Changeset for user registration with email and password.

  ## Examples

      iex> registration_changeset(%User{}, %{email: "user@example.com", password: "ValidPassword123"})
      %Ecto.Changeset{valid?: true}
  """
  @spec registration_changeset(t() | Ecto.Changeset.t(), map()) :: Ecto.Changeset.t()
  def registration_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password])
    |> validate_email()
    |> validate_password()
  end

  @doc """
  Changeset for updating user email.
  """
  @spec email_changeset(t() | Ecto.Changeset.t(), map()) :: Ecto.Changeset.t()
  def email_changeset(user, attrs) do
    user
    |> cast(attrs, [:email])
    |> validate_email()
    |> case do
      %{changes: %{email: _}} = changeset ->
        put_change(changeset, :email_verified, false)

      changeset ->
        changeset
    end
  end

  @doc """
  Changeset for updating user password.
  """
  @spec password_changeset(t() | Ecto.Changeset.t(), map()) :: Ecto.Changeset.t()
  def password_changeset(user, attrs) do
    user
    |> cast(attrs, [:password])
    |> validate_password()
  end

  @doc """
  Marks a user's email as verified.
  """
  @spec verify_email_changeset(t() | Ecto.Changeset.t()) :: Ecto.Changeset.t()
  def verify_email_changeset(user) do
    change(user, %{email_verified: true})
  end

  # Private validation functions

  @spec validate_email(Ecto.Changeset.t()) :: Ecto.Changeset.t()
  defp validate_email(changeset) do
    changeset
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+\.[^\s]+$/, message: "must be a valid email")
    |> validate_length(:email, max: 160)
    |> unsafe_validate_unique(:email, AuthStralia.Repo)
    |> unique_constraint(:email)
  end

  @spec validate_password(Ecto.Changeset.t()) :: Ecto.Changeset.t()
  defp validate_password(changeset) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 12, max: 80)
    |> validate_format(:password, ~r/[a-z]/,
      message: "must contain at least one lowercase letter"
    )
    |> validate_format(:password, ~r/[A-Z]/,
      message: "must contain at least one uppercase letter"
    )
    |> validate_format(:password, ~r/[0-9]/, message: "must contain at least one digit")
    |> maybe_hash_password()
  end

  @spec maybe_hash_password(Ecto.Changeset.t()) :: Ecto.Changeset.t()
  defp maybe_hash_password(
         %Ecto.Changeset{valid?: true, changes: %{password: password}} = changeset
       ) do
    changeset
    |> put_change(:hashed_password, Argon2.hash_pwd_salt(password))
    |> delete_change(:password)
  end

  defp maybe_hash_password(changeset), do: changeset
end
