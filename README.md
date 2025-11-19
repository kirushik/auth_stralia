# AuthStralia

**AuthStralia** -- a lightweight, production-ready Authentication API in Elixir/Phoenix.
It acts as a centralized identity provider. It issues stateful, revocable **Session Tokens** (stored in DB) and stateless, cryptographic **Auth Claim Tokens** (PASETO v4.public, signed with Ed25519).

This is essentially an "OpenID Connect-lite" Provider, but optimized for modern standards (PASETO > JWT) and specific control flow: users authenticate into Sessions, and then can request Claim Tokens for specific scopes/permissions.
Those Claim Tokens can be consumed by downstream services to authorize user actions, in a stateless manner.
Claim tokens are short-lived, TTL-bound and not revocable (intended to be provided and refreshed with AuthStralia in an automated manner), while Session tokens are long-lived and revocable.

Our authentication methods are pluggable; currently supported are:
 - Password-based login (with Argon2 hashing)
 - OAuth2 / OIDC login (via Assent)
 - Passkey-based login (WebAuthn, via `wax_`)
 
There is a minimal, but functional session-management UI (Phoenix LiveView) for user login, registration, and session management.
On top of that there's an admin UI for managing users, their capabilities and sessions.
 
We also expose a clean, documented REST API (OpenAPI Spec generated via OpenApiSpex) for easy integration into consumer services.


### Development

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).
