import gleam/erlang/process
import gleam/otp/static_supervisor as supervisor
import pog

pub fn connect(db_url: String) -> pog.Connection {
  // you will need a Name to access the db connection pool
  let db_pool_name = process.new_name("db_pool")

  // load the connection config from the db_url
  let assert Ok(config) = pog.url_config(db_pool_name, db_url)
  echo config

  // make a child spec from the config for your pool
  let pool_child_spec =
    config
    |> pog.pool_size(5)
    |> pog.supervised

  // start a supervisor with the child spec
  let _ =
    supervisor.new(supervisor.RestForOne)
    |> supervisor.add(pool_child_spec)
    |> supervisor.start

  // connect
  let db = pog.named_connection(db_pool_name)
  echo db
}
