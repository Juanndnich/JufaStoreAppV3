use super::*;
use jufa_domain::{price, share};

struct Part {
    batch: i64,
    qty: i64,
    cost: i64,
    revenue: i64,
}
fn allocate(c: &Connection, day: &str, qty: i64, cash: i64) -> Result<(Vec<Part>, i64, i64)> {
    if qty == 0 {
        return Err("Jumlah kirim harus positif".into());
    }
    let mut stmt=c.prepare("SELECT b.id,available,balance FROM batches b JOIN entries e ON e.id=b.id WHERE available>0 AND day<=? ORDER BY day,b.id").map_err(error)?;
    let rows = stmt
        .query_map([day], |r| {
            Ok((
                r.get::<_, i64>(0)?,
                r.get::<_, i64>(1)?,
                r.get::<_, i64>(2)?,
            ))
        })
        .map_err(error)?;
    let (mut left, mut money, mut total, mut stock) = (qty, cash, 0i64, 0i64);
    let mut parts = vec![];
    for row in rows {
        let (batch, n, v) = row.map_err(error)?;
        stock = stock.checked_add(n).ok_or("Saldo terlalu besar")?;
        if left == 0 {
            continue;
        }
        let take = n.min(left);
        let cost = share(v, take, n)?;
        let revenue = share(money, take, left)?;
        parts.push(Part {
            batch,
            qty: take,
            cost,
            revenue,
        });
        money -= revenue;
        left -= take;
        total = total.checked_add(cost).ok_or("Modal terlalu besar")?;
    }
    Ok((parts, total, stock))
}
// An entered invoice is authoritative when the calculator derives its rounded rate.
fn invoice(o: &V) -> Result<i64> {
    let ordered = number(o, "ordered")?;
    let rate = number(o, "rate")?;
    let computed = price(ordered, rate)?;
    if o.get("invoice").is_none() {
        return Ok(computed);
    }
    let entered = number(o, "invoice")?;
    if jufa_domain::rate(ordered, entered)? != rate {
        return Err("Total dan rate tidak cocok".into());
    }
    Ok(entered)
}
pub(super) fn quote(c: &Connection, o: &V) -> Result<V> {
    let d = day(field(o, "day")?)?;
    let q = number(o, "qty")?;
    let expected = invoice(o)?;
    let cash = number(o, "cash")?;
    let (parts, cost, stock) = allocate(c, d, q, cash)?;
    if stock < q {
        return Ok(json!({"stock":stock,"short":q-stock,"expected":expected}));
    }
    let batches: Vec<_> = parts
        .iter()
        .map(|p| json!({"id":p.batch,"qty":p.qty,"cost":p.cost}))
        .collect();
    Ok(
        json!({"stock":stock,"left":stock-q,"cost":cost,"expected":expected,"profit":cash-cost,"short":0,"diff":cash-expected,"extra":q-number(o,"ordered")?,"batches":batches}),
    )
}
pub(super) fn post(c: &Connection, o: &V, id: i64, kind: &str) -> Result<()> {
    let d = day(field(o, "day")?)?;
    let stamp = number(o, "stamp")?;
    let label = field(o, "label")?;
    let note = field(o, "note")?;
    let last: Option<String> = c
        .query_row(
            "SELECT max(day) FROM entries WHERE kind!='repay'",
            [],
            |r| r.get(0),
        )
        .map_err(error)?;
    if last.is_some_and(|l| l.as_str() > d) {
        return Err("Tanggal mendahului mutasi stok terakhir".into());
    }
    let (mut qty, mut cost, mut cash, mut rate, mut ordered, mut expected) = (0, 0, 0, 0, 0, 0);
    let mut original = None;
    let mut parts = vec![];
    let mut loan = 0;
    let (mut initial, mut basis) = (0, 0);
    let mut due = "";
    match kind {
        "stock" | "opening" => {
            qty = number(o, "qty")?;
            cost = number(o, "cost")?;
            loan = number(o, "loan")?;
            due = field(o, "due")?;
            initial = qty;
            basis = cost;
            if kind == "opening" && o.get("initial").is_some() {
                initial = number(o, "initial")?;
                basis = number(o, "basis")?;
                let remaining = if qty == 0 {
                    0
                } else {
                    share(basis, qty, initial)?
                };
                if remaining != cost {
                    return Err("Modal pembukaan tidak cocok".into());
                }
            }
            if label.is_empty()
                || initial == 0
                || basis == 0
                || (qty == 0 && loan == 0)
                || loan > basis
                || (loan > 0 && day(due)? < d && !(kind == "opening" && o.get("initial").is_some()))
            {
                return Err("Periksa sumber, jumlah, modal, dan jatuh tempo".into());
            }
        }
        "sale" | "use" => {
            let sent = number(o, "qty")?;
            qty = -sent;
            if kind == "sale" {
                match o.get("channel") {
                    None => (),
                    Some(v) if v == "visend" => (),
                    Some(v) if v == "gig" => {
                        if field(o, "game")?.is_empty()
                            || field(o, "item")?.is_empty()
                            || field(o, "recipient")?.is_empty()
                        {
                            return Err("Lengkapi game, item dan penerima hadiah".into());
                        }
                    }
                    _ => return Err("Jenis penjualan tidak dikenal".into()),
                }
                ordered = number(o, "ordered")?;
                rate = number(o, "rate")?;
                cash = number(o, "cash")?;
                expected = invoice(o)?;
                if expected == 0 {
                    return Err("Tagihan tidak boleh nol".into());
                }
            } else if label.is_empty() {
                return Err("Isi tujuan pemakaian".into());
            }
            let stock;
            (parts, cost, stock) = allocate(c, d, sent, cash)?;
            if sent > stock {
                return Err(format!("Stok kurang {} R$", sent - stock));
            }
            if kind == "sale" {
                if number(o, "quotedCost")? != cost || number(o, "quotedStock")? != stock {
                    return Err("Stok berubah. Tinjau ulang penjualan.".into());
                }
                if (cash < cost || sent != ordered || expected != cash) && o["confirmed"] != true {
                    return Err("Konfirmasi selisih atau kerugian terlebih dahulu".into());
                }
            }
        }
        "reverse" => {
            let key = number(o, "sale")?;
            if note.is_empty() || o["confirmed"] != true {
                return Err("Periksa alasan dan konfirmasi pembatalan".into());
            }
            (qty,cash,cost)=c.query_row("SELECT -delta,-cash,-cost FROM entries WHERE id=?1 AND kind='sale' AND NOT EXISTS (SELECT 1 FROM entries WHERE original=?1)",[key],|r|Ok((r.get(0)?,r.get(1)?,r.get(2)?))).optional().map_err(error)?.ok_or("Bukti tidak ditemukan atau sudah dikoreksi")?;
            original = Some(key);
            let changed=c.execute("UPDATE batches AS b SET available=available+a.qty,balance=balance+a.cost FROM allocations a WHERE a.batch=b.id AND a.entry=?",[key]).map_err(error)?;
            if changed == 0 {
                return Err("Rincian stok asal tidak ditemukan".into());
            }
        }
        "repay" => {
            let key = number(o, "batch")?;
            cash = c
                .query_row(
                    "SELECT loan FROM batches WHERE id=? AND loan>0 AND repaid IS NULL",
                    [key],
                    |r| r.get(0),
                )
                .optional()
                .map_err(error)?
                .ok_or("Pinjaman tidak aktif")?;
        }
        _ => return Err("Operasi tidak dikenal".into()),
    }
    c.execute(
        "INSERT INTO entries VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)",
        params![
            id, kind, d, stamp, label, note, ordered, rate, expected, qty, cash, cost, original
        ],
    )
    .map_err(error)?;
    match kind {
        "stock" | "opening" => {
            c.execute(
                "INSERT INTO batches VALUES(?,?,?,?,?,?,?,NULL)",
                params![id, initial, qty, basis, cost, loan, due],
            )
            .map_err(error)?;
        }
        "repay" => {
            c.execute(
                "UPDATE batches SET repaid=? WHERE id=?",
                params![id, number(o, "batch")?],
            )
            .map_err(error)?;
        }
        _ => {
            for a in parts {
                c.execute(
                    "INSERT INTO allocations VALUES(?,?,?,?,?)",
                    params![id, a.batch, a.qty, a.cost, a.revenue],
                )
                .map_err(error)?;
                c.execute(
                    "UPDATE batches SET available=available-?,balance=balance-? WHERE id=?",
                    params![a.qty, a.cost, a.batch],
                )
                .map_err(error)?;
            }
        }
    }
    Ok(())
}
