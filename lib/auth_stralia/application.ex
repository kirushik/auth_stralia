defmodule AuthStralia.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      AuthStraliaWeb.Telemetry,
      AuthStralia.Repo,
      {DNSCluster, query: Application.get_env(:auth_stralia, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: AuthStralia.PubSub},
      # Start a worker by calling: AuthStralia.Worker.start_link(arg)
      # {AuthStralia.Worker, arg},
      # Start to serve requests, typically the last entry
      AuthStraliaWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AuthStralia.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    AuthStraliaWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
