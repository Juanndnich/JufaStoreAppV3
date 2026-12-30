uniffi::setup_scaffolding!();
#[derive(Debug, thiserror::Error, uniffi::Error)]
pub enum StoreError {
    #[error("{reason}")]
    Invalid { reason: String },
}
#[uniffi::export]
pub fn execute(database_path: String, request: String) -> Result<String, StoreError> {
    jufa_application::dispatch(&database_path, &request)
        .map_err(|reason| StoreError::Invalid { reason })
}
