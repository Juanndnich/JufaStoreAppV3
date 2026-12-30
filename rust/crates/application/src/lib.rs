//! Single writer for the local store. All commands are validated on replay too.
mod backup;
mod ledger;
mod legacy;
mod query;
use jufa_domain::{Result, MAX};
use jufa_storage::error;
use rusqlite::{params, Connection, OptionalExtension, TransactionBehavior};
use serde_json::{json, Value as V};

fn number(o: &V, key: &str) -> Result<i64> {
    o[key]
        .as_i64()
        .filter(|v| (0..=MAX).contains(v))
        .ok_or_else(|| format!("Periksa nilai {key}"))
}
fn field<'a>(o: &'a V, key: &str) -> Result<&'a str> {
    o[key]
        .as_str()
        .map(str::trim)
        .filter(|s| s.len() <= 512)
        .ok_or_else(|| format!("Periksa isian {key}"))
}
fn day(s: &str) -> Result<&str> {
    let bad = || "Tanggal tidak valid".to_string();
    if s.len() != 10
        || !s.bytes().enumerate().all(|(i, b)| {
            if i == 4 || i == 7 {
                b == b'-'
            } else {
                b.is_ascii_digit()
            }
        })
    {
        return Err(bad());
    }
    let y: i32 = s[..4].parse().map_err(|_| bad())?;
    let m: usize = s[5..7].parse().map_err(|_| bad())?;
    let d: usize = s[8..].parse().map_err(|_| bad())?;
    let leap = y % 4 == 0 && (y % 100 != 0 || y % 400 == 0);
    if !(1970..=9999).contains(&y)
        || m == 0
        || m > 12
        || d == 0
        || d > [
            0,
            31,
            if leap { 29 } else { 28 },
            31,
            30,
            31,
            30,
            31,
            31,
            30,
            31,
            30,
            31,
        ][m]
    {
        return Err(bad());
    }
    Ok(s)
}
fn apply(c: &Connection, o: &V) -> Result<V> {
    let kind = field(o, "kind")?;
    let token = field(o, "token")?;
    if token.is_empty() || token.len() > 128 {
        return Err("ID operasi tidak valid".into());
    }
    let payload = o.to_string();
    let prior: Option<(i64, String)> = c
        .query_row(
            "SELECT seq,payload FROM operations WHERE token=?",
            [token],
            |r| Ok((r.get(0)?, r.get(1)?)),
        )
        .optional()
        .map_err(error)?;
    if let Some((id, old)) = prior {
        if old != payload {
            return Err("ID operasi sudah dipakai".into());
        }
        return Ok(json!({"id":id}));
    }
    c.execute(
        "INSERT INTO operations(token,payload) VALUES(?,?)",
        params![token, payload],
    )
    .map_err(error)?;
    let id = c.last_insert_rowid();
    match kind {
        "profile" => {
            if o.get("stamp").is_some() {
                number(o, "stamp")?;
            }
            if field(o, "store")?.is_empty() || field(o, "owner")?.is_empty() {
                return Err("Lengkapi nama toko dan kasir".into());
            }
            number(o, "rate")?;
            number(o, "threshold")?;
            for key in ["font", "theme", "phone", "bio"] {
                field(o, key)?;
            }
            for key in o.as_object().unwrap().keys() {
                if ![
                    "kind",
                    "token",
                    "stamp",
                    "store",
                    "owner",
                    "phone",
                    "bio",
                    "rate",
                    "threshold",
                    "font",
                    "theme",
                    "alerts",
                ]
                .contains(&key.as_str())
                {
                    return Err("Kolom profil tidak dikenal".into());
                }
            }
            c.execute("INSERT OR REPLACE INTO profile VALUES(1,?)", [payload])
                .map_err(error)?;
        }
        "legacy" => backup::legacy(c, o, id)?,
        _ => ledger::post(c, o, id, kind)?,
    }
    Ok(json!({"id":id}))
}
pub fn dispatch(path: &str, input: &str) -> Result<String> {
    if input.len() > 32 * 1024 * 1024 {
        return Err("Berkas terlalu besar".into());
    }
    let o: V = serde_json::from_str(input).map_err(|_| "Format perintah tidak valid")?;
    let kind = field(&o, "kind")?;
    if kind == "calculate" {
        return Ok(query::calculate(&o)?.to_string());
    }
    if kind == "readDevice" {
        let root = std::path::Path::new(path)
            .parent()
            .and_then(|dir| dir.parent())
            .ok_or("Lokasi penyimpanan tidak valid")?;
        let old = root.join("app_flutter/jufa_store_v3_db.sqlite");
        return Ok(legacy::read(&old, &o["preferences"])?.to_string());
    }
    let mut c = jufa_storage::open(path)?;
    if kind == "restore" {
        let safe = format!("{}.before-{}", path, number(&o, "stamp")?);
        jufa_storage::safety_copy(&c, &safe)?;
    }
    let tx = c
        .transaction_with_behavior(TransactionBehavior::Immediate)
        .map_err(error)?;
    let v = match kind {
        "snapshot" => query::snapshot(&tx, &o)?,
        "history" => query::history(&tx, &o)?,
        "quote" => ledger::quote(&tx, &o)?,
        "export" => backup::export(&tx)?,
        "inspect" | "restore" => backup::load(&tx, &o)?,
        _ => apply(&tx, &o)?,
    };
    if kind == "inspect" {
        tx.rollback().map_err(error)?
    } else {
        tx.commit().map_err(error)?
    }
    Ok(v.to_string())
}
#[cfg(test)]
mod tests;
