//! A portable backup replays original commands, never SQL supplied by a file.
use super::*;
use jufa_domain::share;

// The old JSON may also contain PIN settings, pairing keys and unrelated modules.
// Only the sale fields used by the read-only archive belong in the new journal.
pub(super) fn archive_rows(source: &V) -> Result<V> {
    let rows = source["salesTransactions"]
        .as_array()
        .ok_or("Arsip penjualan tidak lengkap")?;
    let mut sales = Vec::new();
    for row in rows.iter().filter(|row| row["saleType"] == "robux") {
        let date = field(row, "saleDate")?;
        day(date.get(..10).ok_or("Tanggal arsip tidak lengkap")?)?;
        sales.push(json!({
            "saleType":"robux", "saleDate":date, "robuxAmount":number(row, "robuxAmount")?,
            "robloxUsername":row["robloxUsername"].as_str().unwrap_or("Robux"),
            "paidAmount":row["paidAmount"].as_i64().unwrap_or(0),
            "costAmount":row["costAmount"].as_i64().unwrap_or(0)
        }));
    }
    Ok(json!({"salesTransactions":sales}))
}

pub(super) fn export(c: &Connection) -> Result<V> {
    let mut stmt = c
        .prepare("SELECT payload FROM operations ORDER BY seq")
        .map_err(error)?;
    let rows = stmt
        .query_map([], |r| r.get::<_, String>(0))
        .map_err(error)?;
    let mut log = vec![];
    for row in rows {
        let mut op = serde_json::from_str::<V>(&row.map_err(error)?).map_err(|_| "Log rusak")?;
        if op["kind"] == "legacy" {
            op["archive"] = archive_rows(&op["archive"])?;
        }
        log.push(op);
    }
    let out = json!({"app":"com.jufastore.app","format":1,"operations":log});
    if out.to_string().len() > 24 * 1024 * 1024 {
        return Err("Ukuran melebihi batas ekspor".into());
    }
    Ok(out)
}
pub(super) fn legacy(c: &Connection, o: &V, id: i64) -> Result<()> {
    if id != 1 {
        return Err("Arsip lama harus menjadi data pertama".into());
    }
    c.execute("INSERT INTO legacy VALUES(1,?)", [o["archive"].to_string()])
        .map_err(error)?;
    Ok(())
}
fn old(c: &Connection, v: &V, o: &V) -> Result<usize> {
    if v["schemaVersion"] != 4 {
        return Err("Versi cadangan Flutter belum didukung".into());
    }
    let list = |k: &str| {
        v[k].as_array()
            .ok_or_else(|| format!("Bagian {k} tidak lengkap"))
    };
    let sales = list("salesTransactions")?;
    let uses = list("personalUsages")?;
    let mut batches = list("stockBatches")?.clone();
    batches.sort_by_key(|v| v["purchaseDate"].as_str().unwrap_or("").to_string());
    let mut archived = 0;
    let sold = sales
        .iter()
        .filter(|s| s["saleType"] == "robux")
        .try_fold(0i128, |a, s| {
            day(field(s, "saleDate")?
                .get(..10)
                .ok_or("Tanggal penjualan lama tidak lengkap")?)?;
            archived += 1;
            number(s, "robuxAmount").map(|n| a + i128::from(n))
        })?;
    let used = uses.iter().try_fold(0i128, |a, s| {
        number(s, "robuxAmount").map(|n| a + i128::from(n))
    })?;
    let (mut sum_sold, mut sum_used) = (0i128, 0i128);
    let today = day(field(o, "day")?)?;
    let prefs = &v["preferences"];
    let rate = (prefs["sellRate"].as_f64().unwrap_or(0.0) * 1000.0).round() as i64;
    let store = prefs["storeName"]
        .as_str()
        .filter(|s| !s.trim().is_empty())
        .unwrap_or("Jufa Store");
    let owner = prefs["profileName"]
        .as_str()
        .filter(|s| !s.trim().is_empty())
        .unwrap_or("Kasir");
    apply(
        c,
        &json!({"kind":"legacy","token":"legacy","archive":archive_rows(v)?}),
    )?;
    apply(
        c,
        &json!({"kind":"profile","token":"legacy-profile","store":store,"owner":owner,"rate":rate,"threshold":prefs["lowStockThreshold"].as_i64().unwrap_or(0),"phone":prefs["adminWhatsapp"].as_str().unwrap_or(""),"bio":prefs["profileBio"].as_str().unwrap_or(""),"font":"Inter","theme":"Gelap","alerts":true}),
    )?;
    for (i, b) in batches.iter().enumerate() {
        let q = number(b, "remainingRobux")?;
        let n = number(b, "initialRobux")?;
        let s = number(b, "soldRobux")?;
        let u = number(b, "personalUsedRobux")?;
        sum_sold += i128::from(s);
        sum_used += i128::from(u);
        if n == 0 || q + s + u != n {
            return Err(format!("Saldo batch {} tidak cocok", i + 1));
        }
        let borrowed = number(b, "loanAmount")?;
        let loan = if borrowed > 0
            && !b["isLoanPaid"]
                .as_bool()
                .ok_or("Status pinjaman tidak lengkap")?
        {
            borrowed
        } else {
            0
        };
        if q == 0 && loan == 0 {
            continue;
        }
        let due = if loan > 0 {
            day(field(b, "dueDate")?
                .get(..10)
                .ok_or("Jatuh tempo lama tidak lengkap")?)?
        } else {
            ""
        };
        let basis = number(b, "totalCost")?;
        let cost = if q == 0 { 0 } else { share(basis, q, n)? };
        apply(
            c,
            &json!({"kind":"opening","token":format!("legacy-{i}"),"day":today,"stamp":number(o,"stamp")?,"qty":q,"cost":cost,"initial":n,"basis":basis,"label":field(b,"sourceName")?,"note":"Saldo awal dari versi lama","loan":loan,"due":due}),
        )?;
    }
    if sold != sum_sold || used != sum_used {
        return Err("Total riwayat dan saldo lama berbeda. Impor dibatalkan.".into());
    }
    Ok(archived)
}
pub(super) fn load(c: &Connection, o: &V) -> Result<V> {
    let v = &o["data"];
    let legacy = v["app"] == "jufa_store";
    let before: i64 = c
        .query_row("SELECT count(*) FROM entries", [], |r| r.get(0))
        .map_err(error)?;
    if legacy {
        let has_archive: bool = c
            .query_row("SELECT EXISTS(SELECT 1 FROM legacy)", [], |r| r.get(0))
            .map_err(error)?;
        if before != 0 || has_archive {
            return Err("Impor versi lama hanya untuk toko tanpa transaksi atau arsip.".into());
        }
    }
    c.execute_batch("DELETE FROM allocations;DELETE FROM batches;DELETE FROM entries;DELETE FROM profile;DELETE FROM legacy;DELETE FROM operations;").map_err(error)?;
    let mut archived = 0;
    if legacy {
        archived = old(c, v, o)?
    } else {
        if v["format"] != 1 || v["app"] != "com.jufastore.app" {
            return Err("Format cadangan tidak cocok".into());
        }
        let ops = v["operations"].as_array().ok_or("Catatan tidak lengkap")?;
        for (i, row) in ops.iter().enumerate() {
            let clean;
            let command = if row["kind"] == "legacy" {
                clean = json!({"kind":"legacy","token":field(row,"token")?,"archive":archive_rows(&row["archive"])?});
                &clean
            } else {
                row
            };
            if apply(c, command)?["id"] != (i + 1) as i64 {
                return Err("ID cadangan ganda".into());
            }
        }
    }
    let (count, delta): (i64, i64) = c
        .query_row(
            "SELECT count(*),coalesce(sum(delta),0) FROM entries",
            [],
            |r| Ok((r.get(0)?, r.get(1)?)),
        )
        .map_err(error)?;
    let stock: i64 = c
        .query_row("SELECT coalesce(sum(available),0) FROM batches", [], |r| {
            r.get(0)
        })
        .map_err(error)?;
    if let Some(today) = o.get("day") {
        let today = day(today.as_str().ok_or("Tanggal pemulihan tidak valid")?)?;
        let future: bool = c
            .query_row(
                "SELECT EXISTS(SELECT 1 FROM entries WHERE day > ?)",
                [today],
                |r| r.get(0),
            )
            .map_err(error)?;
        if future {
            return Err(
                "Ada transaksi setelah tanggal hari ini. Periksa tanggal HP dan cadangan.".into(),
            );
        }
    }
    if delta != stock
        || !c
            .query_row("SELECT EXISTS(SELECT 1 FROM profile)", [], |r| {
                r.get::<_, bool>(0)
            })
            .map_err(error)?
    {
        return Err("Profil atau saldo tidak valid".into());
    }
    let outstanding: i64 = c
        .query_row(
            "SELECT coalesce(sum(loan),0) FROM batches WHERE repaid IS NULL",
            [],
            |r| r.get(0),
        )
        .map_err(error)?;
    Ok(
        json!({"legacy":legacy,"archived":archived,"before":before,"entries":count,"stock":stock,"outstanding":outstanding}),
    )
}
