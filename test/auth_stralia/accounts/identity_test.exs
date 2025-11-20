defmodule AuthStralia.Accounts.IdentityTest do
  use AuthStralia.DataCase, async: true

  alias AuthStralia.Accounts.Identity

  describe "changeset/2" do
    @valid_attrs %{
      provider: :google,
      provider_user_id: "12345",
      user_id: Ecto.UUID.generate()
    }

    test "with valid attributes" do
      changeset = Identity.changeset(%Identity{}, @valid_attrs)
      assert changeset.valid?
    end

    test "requires provider" do
      attrs = Map.delete(@valid_attrs, :provider)
      changeset = Identity.changeset(%Identity{}, attrs)
      assert %{provider: ["can't be blank"]} = errors_on(changeset)
    end

    test "requires provider_user_id" do
      attrs = Map.delete(@valid_attrs, :provider_user_id)
      changeset = Identity.changeset(%Identity{}, attrs)
      assert %{provider_user_id: ["can't be blank"]} = errors_on(changeset)
    end

    test "requires user_id" do
      attrs = Map.delete(@valid_attrs, :user_id)
      changeset = Identity.changeset(%Identity{}, attrs)
      assert %{user_id: ["can't be blank"]} = errors_on(changeset)
    end

    test "validates provider is in allowed list" do
      attrs = %{@valid_attrs | provider: :invalid}
      changeset = Identity.changeset(%Identity{}, attrs)
      assert %{provider: ["is invalid"]} = errors_on(changeset)
    end

    test "accepts all valid providers" do
      for provider <- [:local, :google, :github, :passkey] do
        attrs = %{@valid_attrs | provider: provider}
        changeset = Identity.changeset(%Identity{}, attrs)
        assert changeset.valid?, "Provider #{provider} should be valid"
      end
    end
  end

  describe "providers/0" do
    test "returns list of supported providers" do
      providers = Identity.providers()
      assert :local in providers
      assert :google in providers
      assert :github in providers
      assert :passkey in providers
    end
  end
end
