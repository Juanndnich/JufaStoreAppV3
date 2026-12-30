use rusqlite::{Connection, TransactionBehavior};
use std::path::Path;
pub fn open(path: &str) -> Result<Connection, String> {
    let mut c = Connection::open(path).map_err(error)?;
    c.busy_timeout(std::time::Duration::from_secs(5))
        .map_err(error)?;
    c.execute_batch("PRAGMA foreign_keys=ON; PRAGMA synchronous=FULL; PRAGMA trusted_schema=OFF;")
        .map_err(error)?;
    let tx = c
        .transaction_with_behavior(TransactionBehavior::Immediate)
        .map_err(error)?;
    let version: i64 = tx
        .query_row("PRAGMA user_version", [], |r| r.get(0))
        .map_err(error)?;
    let app: i64 = tx
        .query_row("PRAGMA application_id", [], |r| r.get(0))
        .map_err(error)?;
    match (app, version) {
        (0, 0)
            if tx
                .query_row("SELECT count(*) FROM sqlite_master", [], |r| {
                    r.get::<_, i64>(0)
                })
                .map_err(error)?
                == 0 =>
        {
            tx.execute_batch(include_str!("schema.sql"))
                .map_err(error)?
        }
        (1247102529, 1) => (),
        _ => return Err("Format data berbeda. Data asli tetap tersimpan.".into()),
    }
    tx.commit().map_err(error)?;
    Ok(c)
}
pub fn safety_copy(c: &Connection, path: &str) -> Result<(), String> {
    if Path::new(path).exists() {
        return Err("Cadangan pengaman sudah ada".into());
    }
    c.backup(rusqlite::DatabaseName::Main, path, None)
        .map_err(error)?;
    let db = Connection::open_with_flags(path, rusqlite::OpenFlags::SQLITE_OPEN_READ_ONLY)
        .map_err(error)?;
    let check: String = db
        .query_row("PRAGMA integrity_check", [], |r| r.get(0))
        .map_err(error)?;
    if check != "ok" {
        return Err("Salinan pengaman gagal diverifikasi".into());
    }
    Ok(())
}
pub fn error(e: rusqlite::Error) -> String {
    format!("Operasi database gagal ({:?})", e.sqlite_error_code())
}
