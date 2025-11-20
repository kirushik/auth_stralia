defmodule AuthStralia.Accounts do
  @moduledoc """
  The Accounts context manages users and their authentication identities.

  This context provides functions for:
  - User registration and management
  - Password-based authentication
  - Multi-provider identity management
  - Email verification workflows
  """

  import Ecto.Query, warn: false

  alias AuthStralia.Accounts.{Identity, User}
  alias AuthStralia.Repo

  ## User functions

  @doc """
  Returns the list of users.

  ## Examples

      iex> list_users()
      [%User{}, ...]
  """
  @spec list_users() :: [User.t()]
  def list_users do
    Repo.all(User)
  end

  @doc """
  Gets a single user.

  Returns `nil` if the user does not exist.

  ## Examples

      iex> get_user(123)
      %User{}

      iex> get_user(456)
      nil
  """
  @spec get_user(binary()) :: User.t() | nil
  def get_user(id) do
    Repo.get(User, id)
  end

  @doc """
  Gets a single user, raising if it does not exist.

  ## Examples

      iex> get_user!(123)
      %User{}

      iex> get_user!(456)
      ** (Ecto.NoResultsError)
  """
  @spec get_user!(binary()) :: User.t()
  def get_user!(id) do
    Repo.get!(User, id)
  end

  @doc """
  Gets a user by email.

  ## Examples

      iex> get_user_by_email("user@example.com")
      %User{}

      iex> get_user_by_email("nonexistent@example.com")
      nil
  """
  @spec get_user_by_email(String.t()) :: User.t() | nil
  def get_user_by_email(email) when is_binary(email) do
    Repo.get_by(User, email: email)
  end

  @doc """
  Registers a new user with email and password.

  Creates both a User record and a local Identity record atomically.
  If either operation fails, the entire transaction is rolled back.

  ## Examples

      iex> register_user(%{email: "user@example.com", password: "ValidPassword1"})
      {:ok, %User{}}

      iex> register_user(%{email: "invalid", password: "short"})
      {:error, :user, %Ecto.Changeset{}, %{}}
  """
  @spec register_user(map()) :: {:ok, User.t()} | {:error, atom(), any(), map()}
  def register_user(attrs) do
    Ecto.Multi.new()
    |> Ecto.Multi.insert(:user, User.registration_changeset(%User{}, attrs))
    |> Ecto.Multi.insert(:identity, fn %{user: user} ->
      Identity.changeset(%Identity{}, %{
        provider: :local,
        provider_user_id: user.email,
        user_id: user.id
      })
    end)
    |> Repo.transaction()
    |> case do
      {:ok, %{user: user}} ->
        {:ok, user}

      {:error, _failed_operation, _failed_value, _changes_so_far} = error ->
        error
    end
  end

  @doc """
  Updates a user.

  ## Examples

      iex> update_user(user, %{email: "newemail@example.com"})
      {:ok, %User{}}

      iex> update_user(user, %{email: "invalid"})
      {:error, %Ecto.Changeset{}}
  """
  @spec update_user(User.t(), map()) :: {:ok, User.t()} | {:error, Ecto.Changeset.t()}
  def update_user(%User{} = user, attrs) do
    user
    |> User.email_changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a user.

  ## Examples

      iex> delete_user(user)
      {:ok, %User{}}

      iex> delete_user(user)
      {:error, %Ecto.Changeset{}}
  """
  @spec delete_user(User.t()) :: {:ok, User.t()} | {:error, Ecto.Changeset.t()}
  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.

  ## Examples

      iex> change_user(user)
      %Ecto.Changeset{data: %User{}}
  """
  @spec change_user(User.t(), map()) :: Ecto.Changeset.t()
  def change_user(%User{} = user, attrs \\ %{}) do
    User.registration_changeset(user, attrs)
  end

  ## Authentication functions

  @doc """
  Authenticates a user by email and password.

  Returns `{:ok, user}` if credentials are valid, `{:error, :invalid_credentials}` otherwise.

  ## Examples

      iex> authenticate_by_email_password("user@example.com", "ValidPassword1")
      {:ok, %User{}}

      iex> authenticate_by_email_password("user@example.com", "wrong")
      {:error, :invalid_credentials}
  """
  @spec authenticate_by_email_password(String.t(), String.t()) ::
          {:ok, User.t()} | {:error, :invalid_credentials}
  def authenticate_by_email_password(email, password)
      when is_binary(email) and is_binary(password) do
    user = get_user_by_email(email)

    cond do
      user && user.hashed_password && Argon2.verify_pass(password, user.hashed_password) ->
        {:ok, user}

      user ->
        Argon2.no_user_verify()
        {:error, :invalid_credentials}

      true ->
        Argon2.no_user_verify()
        {:error, :invalid_credentials}
    end
  end

  @doc """
  Updates a user's password.

  ## Examples

      iex> update_user_password(user, %{password: "NewValidPassword1"})
      {:ok, %User{}}
  """
  @spec update_user_password(User.t(), map()) :: {:ok, User.t()} | {:error, Ecto.Changeset.t()}
  def update_user_password(%User{} = user, attrs) do
    user
    |> User.password_changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Marks a user's email as verified.

  ## Examples

      iex> verify_user_email(user)
      {:ok, %User{}}
  """
  @spec verify_user_email(User.t()) :: {:ok, User.t()} | {:error, Ecto.Changeset.t()}
  def verify_user_email(%User{} = user) do
    user
    |> User.verify_email_changeset()
    |> Repo.update()
  end

  ## Identity functions

  @doc """
  Lists all identities for a user.

  ## Examples

      iex> list_user_identities(user)
      [%Identity{}, ...]
  """
  @spec list_user_identities(User.t()) :: [Identity.t()]
  def list_user_identities(%User{} = user) do
    Repo.all(from i in Identity, where: i.user_id == ^user.id)
  end

  @doc """
  Gets a single identity.

  ## Examples

      iex> get_identity(123)
      %Identity{}

      iex> get_identity(456)
      nil
  """
  @spec get_identity(binary()) :: Identity.t() | nil
  def get_identity(id) do
    Repo.get(Identity, id)
  end

  @doc """
  Gets an identity by provider and provider user ID.

  ## Examples

      iex> get_identity_by_provider(:google, "12345")
      %Identity{}

      iex> get_identity_by_provider(:google, "nonexistent")
      nil
  """
  @spec get_identity_by_provider(Identity.provider(), String.t()) :: Identity.t() | nil
  def get_identity_by_provider(provider, provider_user_id)
      when is_atom(provider) and is_binary(provider_user_id) do
    Repo.get_by(Identity, provider: provider, provider_user_id: provider_user_id)
  end

  @doc """
  Creates a local identity for a user.

  Used internally during user registration.
  """
  @spec create_local_identity(User.t()) :: {:ok, Identity.t()} | {:error, Ecto.Changeset.t()}
  def create_local_identity(%User{} = user) do
    %Identity{}
    |> Identity.changeset(%{
      provider: :local,
      provider_user_id: user.email,
      user_id: user.id
    })
    |> Repo.insert()
  end

  @doc """
  Creates an identity for a user.

  ## Examples

      iex> create_identity(%{provider: :google, provider_user_id: "12345", user_id: user.id})
      {:ok, %Identity{}}
  """
  @spec create_identity(map()) :: {:ok, Identity.t()} | {:error, Ecto.Changeset.t()}
  def create_identity(attrs) do
    %Identity{}
    |> Identity.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Deletes an identity.

  ## Examples

      iex> delete_identity(identity)
      {:ok, %Identity{}}
  """
  @spec delete_identity(Identity.t()) :: {:ok, Identity.t()} | {:error, Ecto.Changeset.t()}
  def delete_identity(%Identity{} = identity) do
    Repo.delete(identity)
  end
end
