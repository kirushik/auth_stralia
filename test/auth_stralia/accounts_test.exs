defmodule AuthStralia.AccountsTest do
  use AuthStralia.DataCase, async: true

  alias AuthStralia.Accounts
  alias AuthStralia.Accounts.{Identity, User}

  describe "users" do
    @valid_attrs %{
      email: "user@example.com",
      password: "ValidPassword123"
    }
    @update_attrs %{
      email: "updated@example.com"
    }
    @invalid_attrs %{
      email: "invalid",
      password: "short"
    }

    test "list_users/0 returns all users" do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      assert Accounts.list_users() == [user]
    end

    test "get_user/1 returns the user with given id" do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      assert Accounts.get_user(user.id).id == user.id
    end

    test "get_user!/1 returns the user with given id" do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      assert Accounts.get_user!(user.id).id == user.id
    end

    test "get_user_by_email/1 returns the user with given email" do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      assert Accounts.get_user_by_email(user.email).id == user.id
    end

    test "get_user_by_email/1 returns nil for nonexistent email" do
      assert Accounts.get_user_by_email("nonexistent@example.com") == nil
    end

    test "register_user/1 with valid data creates a user" do
      assert {:ok, %User{} = user} = Accounts.register_user(@valid_attrs)
      assert user.email == "user@example.com"
      assert user.email_verified == false
      assert user.hashed_password != nil
      assert user.password == nil
    end

    test "register_user/1 creates a local identity" do
      assert {:ok, %User{} = user} = Accounts.register_user(@valid_attrs)
      identities = Accounts.list_user_identities(user)
      assert length(identities) == 1
      assert hd(identities).provider == :local
    end

    test "register_user/1 with invalid data returns error changeset" do
      assert {:error, :user, %Ecto.Changeset{}, %{}} = Accounts.register_user(@invalid_attrs)
    end

    test "register_user/1 with duplicate email returns error" do
      {:ok, _user} = Accounts.register_user(@valid_attrs)
      assert {:error, :user, %Ecto.Changeset{}, %{}} = Accounts.register_user(@valid_attrs)
    end

    test "update_user/2 with valid data updates the user" do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      assert {:ok, %User{} = user} = Accounts.update_user(user, @update_attrs)
      assert user.email == "updated@example.com"
      assert user.email_verified == false
    end

    test "delete_user/1 deletes the user" do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      assert {:ok, %User{}} = Accounts.delete_user(user)
      assert Accounts.get_user(user.id) == nil
    end

    test "delete_user/1 deletes associated identities" do
      {:ok, user} = Accounts.register_user(@valid_attrs)

      {:ok, identity} =
        Accounts.create_identity(%{
          provider: :google,
          provider_user_id: "12345",
          user_id: user.id
        })

      assert {:ok, %User{}} = Accounts.delete_user(user)
      assert Accounts.get_identity(identity.id) == nil
    end

    test "change_user/1 returns a user changeset" do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      assert %Ecto.Changeset{} = Accounts.change_user(user)
    end
  end

  describe "authentication" do
    @valid_attrs %{
      email: "auth@example.com",
      password: "ValidPassword123"
    }

    setup do
      {:ok, user} = Accounts.register_user(@valid_attrs)
      %{user: user}
    end

    test "authenticate_by_email_password/2 with valid credentials", %{user: user} do
      assert {:ok, auth_user} =
               Accounts.authenticate_by_email_password(
                 @valid_attrs.email,
                 @valid_attrs.password
               )

      assert auth_user.id == user.id
    end

    test "authenticate_by_email_password/2 with invalid password" do
      assert {:error, :invalid_credentials} =
               Accounts.authenticate_by_email_password(
                 @valid_attrs.email,
                 "WrongPassword123"
               )
    end

    test "authenticate_by_email_password/2 with nonexistent email" do
      assert {:error, :invalid_credentials} =
               Accounts.authenticate_by_email_password(
                 "nonexistent@example.com",
                 @valid_attrs.password
               )
    end

    test "update_user_password/2 updates the password", %{user: user} do
      new_password = "NewValidPassword456"
      assert {:ok, %User{}} = Accounts.update_user_password(user, %{password: new_password})

      assert {:ok, _} =
               Accounts.authenticate_by_email_password(user.email, new_password)
    end

    test "verify_user_email/1 marks email as verified", %{user: user} do
      assert user.email_verified == false
      assert {:ok, verified_user} = Accounts.verify_user_email(user)
      assert verified_user.email_verified == true
    end
  end

  describe "identities" do
    setup do
      {:ok, user} =
        Accounts.register_user(%{
          email: "identity@example.com",
          password: "ValidPassword123"
        })

      %{user: user}
    end

    test "list_user_identities/1 returns all identities for user", %{user: user} do
      identities = Accounts.list_user_identities(user)
      assert length(identities) == 1
      assert hd(identities).provider == :local
    end

    test "create_identity/1 with valid data creates an identity", %{user: user} do
      attrs = %{
        provider: :google,
        provider_user_id: "google123",
        user_id: user.id
      }

      assert {:ok, %Identity{} = identity} = Accounts.create_identity(attrs)
      assert identity.provider == :google
      assert identity.provider_user_id == "google123"
    end

    test "create_identity/1 prevents duplicate provider/user_id", %{user: user} do
      attrs = %{
        provider: :google,
        provider_user_id: "google123",
        user_id: user.id
      }

      assert {:ok, _} = Accounts.create_identity(attrs)
      assert {:error, %Ecto.Changeset{}} = Accounts.create_identity(attrs)
    end

    test "get_identity_by_provider/2 returns identity", %{user: user} do
      attrs = %{
        provider: :github,
        provider_user_id: "github456",
        user_id: user.id
      }

      {:ok, identity} = Accounts.create_identity(attrs)
      found = Accounts.get_identity_by_provider(:github, "github456")
      assert found.id == identity.id
    end

    test "delete_identity/1 deletes the identity", %{user: user} do
      attrs = %{
        provider: :passkey,
        provider_user_id: "passkey789",
        user_id: user.id
      }

      {:ok, identity} = Accounts.create_identity(attrs)
      assert {:ok, %Identity{}} = Accounts.delete_identity(identity)
      assert Accounts.get_identity(identity.id) == nil
    end
  end
end
