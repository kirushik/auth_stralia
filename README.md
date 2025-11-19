# AuthStralia

**AuthStralia** -- a lightweight, production-ready Authentication API in Elixir/Phoenix.
It acts as a centralized identity provider. It issues stateful, revocable **Session Tokens** (stored in DB) and stateless, cryptographic **Auth Claim Tokens** (PASETO v4.public, signed with Ed25519).


### Development

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).
