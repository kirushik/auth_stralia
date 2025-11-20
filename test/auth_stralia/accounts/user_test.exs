defmodule AuthStralia.Accounts.UserTest do
  use AuthStralia.DataCase, async: true

  alias AuthStralia.Accounts.User

  describe "registration_changeset/2" do
    @valid_attrs %{
      email: "test@example.com",
      password: "ValidPassword123"
    }

    test "with valid attributes" do
      changeset = User.registration_changeset(%User{}, @valid_attrs)
      assert changeset.valid?
      assert get_change(changeset, :hashed_password)
      refute get_change(changeset, :password)
    end

    test "requires email" do
      attrs = Map.delete(@valid_attrs, :email)
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{email: ["can't be blank"]} = errors_on(changeset)
    end

    test "requires password" do
      attrs = Map.delete(@valid_attrs, :password)
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{password: ["can't be blank"]} = errors_on(changeset)
    end

    test "validates email format" do
      attrs = %{@valid_attrs | email: "invalid"}
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{email: ["must be a valid email"]} = errors_on(changeset)
    end

    test "validates email length" do
      attrs = %{@valid_attrs | email: String.duplicate("a", 150) <> "@example.com"}
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{email: ["should be at most 160 character(s)"]} = errors_on(changeset)
    end

    test "validates password length minimum" do
      attrs = %{@valid_attrs | password: "Short1A"}
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{password: [_]} = errors_on(changeset)
    end

    test "validates password length maximum" do
      # 81 chars with complexity
      attrs = %{@valid_attrs | password: String.duplicate("aA1", 27)}
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{password: errors} = errors_on(changeset)
      assert "should be at most 80 character(s)" in errors
    end

    test "validates password has lowercase letter" do
      attrs = %{@valid_attrs | password: "VALIDPASSWORD123"}
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{password: ["must contain at least one lowercase letter"]} = errors_on(changeset)
    end

    test "validates password has uppercase letter" do
      attrs = %{@valid_attrs | password: "validpassword123"}
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{password: ["must contain at least one uppercase letter"]} = errors_on(changeset)
    end

    test "validates password has digit" do
      attrs = %{@valid_attrs | password: "ValidPasswordOnly"}
      changeset = User.registration_changeset(%User{}, attrs)
      assert %{password: ["must contain at least one digit"]} = errors_on(changeset)
    end

    test "hashes password" do
      changeset = User.registration_changeset(%User{}, @valid_attrs)
      hashed = get_change(changeset, :hashed_password)
      assert hashed
      assert String.starts_with?(hashed, "$argon2")
    end
  end

  describe "email_changeset/2" do
    test "updates email and sets email_verified to false" do
      user = %User{email: "old@example.com", email_verified: true}
      changeset = User.email_changeset(user, %{email: "new@example.com"})
      assert changeset.valid?
      assert get_change(changeset, :email) == "new@example.com"
      assert get_change(changeset, :email_verified) == false
    end

    test "does not change email_verified if email not changed" do
      user = %User{email: "same@example.com", email_verified: true}
      changeset = User.email_changeset(user, %{})
      refute get_change(changeset, :email_verified)
    end
  end

  describe "password_changeset/2" do
    test "updates password" do
      user = %User{}
      changeset = User.password_changeset(user, %{password: "NewValidPassword123"})
      assert changeset.valid?
      assert get_change(changeset, :hashed_password)
    end
  end

  describe "verify_email_changeset/1" do
    test "sets email_verified to true" do
      user = %User{email_verified: false}
      changeset = User.verify_email_changeset(user)
      assert get_change(changeset, :email_verified) == true
    end
  end
end
