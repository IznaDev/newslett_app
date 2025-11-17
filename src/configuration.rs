#[derive(serde::Deserialize)]
pub struct Settings {
    pub database: DataBaseSettings,
    pub app_port: u16,
}

#[derive(serde::Deserialize)]
pub struct DataBaseSettings {
    pub username: String,
    pub password: String,
    pub port: u16,
    pub host: String,
    pub db_name: String,
}

pub fn get_configuration() -> Result<Settings, config::ConfigError> {
    let settings = config::Config::builder();
    let config = settings
        .add_source(config::File::with_name("configuration"))
        .build()?;

    config.try_deserialize()
}
