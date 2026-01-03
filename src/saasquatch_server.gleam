import envoy
import gleam/erlang/process
import gleam/int
import gleam/result
import mist
import saasquatch_server/router
import wisp
import wisp/wisp_mist

pub fn main() {
  let port =
    envoy.get("SAASQUATCH_SERVER_PORT")
    |> result.map(int.parse)
    |> result.flatten
    |> result.unwrap(8000)

  // Here we generate a secret key, but in a real application you would want to
  // load this from somewhere so that it is not regenerated on every restart.
  let secret_key_base =
    envoy.get("SAASQUATCH_SERVER_SECRET_KEY")
    |> result.unwrap(wisp.random_string(64))

  let db_url =
    envoy.get("DATABASE_URL")
    |> result.unwrap("postgresql://postgres:postgres@localhost:5432/saasquatch")

  // This sets the logger to print INFO level logs, and other sensible defaults
  // for a web application.
  wisp.configure_logger()

  // Start the Mist web server.
  let assert Ok(_) =
    wisp_mist.handler(router.handle_request, secret_key_base)
    |> mist.new
    |> mist.port(port)
    |> mist.start

  // The web server runs in new Erlang process, so put this one to sleep while
  // it works concurrently.
  process.sleep_forever()
}
