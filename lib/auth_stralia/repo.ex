defmodule AuthStralia.Repo do
  @moduledoc """
  PostgreSQL repository for AuthStralia application.

  Uses Ecto.Repo with UUID primary keys and UTC datetime timestamps.
  """
  use Ecto.Repo,
    otp_app: :auth_stralia,
    adapter: Ecto.Adapters.Postgres
end
