use newsletter::configuration;
use newsletter::startup;
use std::net::TcpListener;

#[tokio::main]
async fn main() -> std::io::Result<()> {
    let app_config = configuration::get_configuration().expect("Failed to load configuration");
    let address = format!("127.0.0.1:{}", app_config.app_port);
    let listener = TcpListener::bind(address)?;
    startup::run(listener)?.await
}
