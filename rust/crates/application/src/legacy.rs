//! Read a consistent snapshot of Drift v5. Never open the source in create/write mode.
use super::*;
use rusqlite::OpenFlags;
use std::path::Path;

pub(super) fn read(path: &Path, preferences: &V) -> Result<V> {
    let mut db = Connection::open_with_flags(path, OpenFlags::SQLITE_OPEN_READ_ONLY)
        .map_err(|_| "Data lama tidak dapat dibuka. Pilih cadangan JSON.")?;
    db.execute_batch("PRAGMA trusted_schema=OFF; PRAGMA query_only=ON;")
        .map_err(error)?;
    let tx = db.transaction().map_err(error)?;
    let version: i64 = tx
        .query_row("PRAGMA user_version", [], |r| r.get(0))
        .map_err(error)?;
    if version != 5 {
        return Err("Gunakan ekspor JSON untuk versi database ini.".into());
    }
    let integrity: String = tx
        .query_row("PRAGMA quick_check", [], |r| r.get(0))
        .map_err(error)?;
    if integrity != "ok" {
        return Err("Data lama rusak. Gunakan salinan JSON yang sehat.".into());
    }
    let mut size = 0;
    let mut rows = |sql: &str| -> Result<Vec<V>> {
        let mut stmt = tx.prepare(sql).map_err(error)?;
        let mut list = Vec::new();
        let mut cursor = stmt.query([]).map_err(error)?;
        while let Some(row) = cursor.next().map_err(error)? {
            let data: String = row.get(0).map_err(error)?;
            size += data.len();
            if size > 23 * 1024 * 1024 {
                return Err(
                    "Data melebihi kapasitas pemindahan. Data asli tetap tersimpan.".into(),
                );
            }
            let item: V = serde_json::from_str(&data).map_err(|_| "Baris lama rusak")?;
            if !item["date"].is_string() {
                return Err("Tanggal lama tidak valid".into());
            }
            list.push(item);
        }
        Ok(list)
    };
    let mut batches = rows("SELECT json_object(
        'id',id,'sourceName',source_name,'initialRobux',initial_robux,'remainingRobux',remaining_robux,
        'soldRobux',sold_robux,'personalUsedRobux',personal_used_robux,'totalCost',total_cost,
        'buyRate',buy_rate,'fundingSource',funding_source,'personalAmount',personal_amount,
        'loanAmount',loan_amount,'isLoanPaid',json(CASE is_loan_paid WHEN 1 THEN 'true' WHEN 0 THEN 'false' ELSE 'null' END),
        'dueDate',datetime(due_date,'unixepoch','localtime'),'loanDate',datetime(loan_date,'unixepoch','localtime'),
        'date',datetime(purchase_date,'unixepoch','localtime'),'notes',notes,
        'revenueGenerated',revenue_generated,'isRemainderInput',is_remainder_input)
        FROM stock_batches ORDER BY purchase_date,id")?;
    let mut sales = rows("SELECT json_object(
        'id',id,'saleType',sale_type,'productName',product_name,'robloxUsername',roblox_username,
        'robuxAmount',robux_amount,'sellRate',sell_rate,'totalPrice',total_price,'costAmount',cost_amount,
        'profitAmount',profit_amount,'paymentStatus',payment_status,'paidAmount',paid_amount,
        'customerWhatsapp',customer_whatsapp,'notes',notes,'durationLabel',duration_label,
        'expiryDate',datetime(expiry_date,'unixepoch','localtime'),'date',datetime(sale_date,'unixepoch','localtime'))
        FROM sales_transactions ORDER BY id")?;
    let mut uses = rows(
        "SELECT json_object(
        'id',id,'robuxAmount',robux_amount,'purpose',purpose,'batchId',batch_id,
        'date',datetime(usage_date,'unixepoch','localtime')) FROM personal_usages ORDER BY id",
    )?;
    for (list, key) in [
        (&mut batches, "purchaseDate"),
        (&mut sales, "saleDate"),
        (&mut uses, "usageDate"),
    ] {
        for row in list {
            let map = row.as_object_mut().ok_or("Format lama tidak valid")?;
            let date = map.remove("date").ok_or("Tanggal lama tidak tersedia")?;
            map.insert(key.to_owned(), date);
        }
    }
    Ok(
        json!({"app":"jufa_store","schemaVersion":4,"preferences":preferences,
        "stockBatches":batches,"salesTransactions":sales,"personalUsages":uses}),
    )
}
