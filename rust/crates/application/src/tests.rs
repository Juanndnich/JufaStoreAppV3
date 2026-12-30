use super::*;
fn db() -> Connection {
    jufa_storage::open(":memory:").unwrap()
}
fn commit(c: &mut Connection, v: V) -> Result<V> {
    let t = c.transaction().unwrap();
    let r = apply(&t, &v)?;
    t.commit().unwrap();
    Ok(r)
}
fn buy(token: &str, q: i64, cost: i64) -> V {
    json!({"kind":"stock","day":"2026-12-29","stamp":1,"qty":q,"cost":cost,"loan":0,"due":"","label":"Batch","note":"","token":token})
}
fn sale(token: &str, ordered: i64, q: i64, cash: i64, stock: i64, cost: i64) -> V {
    json!({"kind":"sale","day":"2026-12-29","stamp":2,"qty":q,"cash":cash,"rate":140000,"ordered":ordered,"quotedStock":stock,"quotedCost":cost,"label":"Robux","note":"","confirmed":true,"token":token})
}
fn balance(c: &Connection) -> (i64, i64) {
    c.query_row(
        "SELECT ifnull(sum(available),0),ifnull(sum(balance),0) FROM batches",
        [],
        |r| Ok((r.get(0)?, r.get(1)?)),
    )
    .unwrap()
}
fn profile() -> V {
    json!({"token":"p","kind":"profile","owner":"A","store":"T","rate":0,"threshold":0,"font":"Inter","theme":"Gelap","phone":"","bio":"","alerts":true})
}

#[test]
fn channels_share_stock_and_replay_with_reversals() {
    let mut c = db();
    commit(&mut c, profile()).unwrap();
    for (token, qty, cost) in [("a", 300, 30000), ("b", 60, 4200), ("c", 640, 54400)] {
        commit(&mut c, buy(token, qty, cost)).unwrap();
    }
    let mut v = sale("v", 280, 300, 42000, 1000, 30000);
    v["channel"] = json!("visend");
    v["rate"] = json!(150000);
    commit(&mut c, v).unwrap();
    let mut g = sale("g", 90, 90, 8100, 700, 6750);
    g["channel"] = json!("gig");
    g["rate"] = json!(90000);
    assert!(commit(&mut c, g.clone()).is_err());
    assert_eq!(balance(&c), (700, 58600));
    g["game"] = json!("Skybound");
    g["item"] = json!("VIP Pass");
    g["recipient"] = json!("Arunika");
    let preview = ledger::quote(&c, &g).unwrap();
    assert_eq!(preview["batches"][0]["qty"], 60);
    assert_eq!(preview["batches"][1]["cost"], 2550);
    assert_eq!(balance(&c), (700, 58600));
    commit(&mut c, g).unwrap();
    let req = json!({"day":"2026-12-29","from":"2026-12-01","to":"2026-12-31","filter":"gig","search":"arunika","offset":0});
    let copy = backup::export(&c).unwrap();
    let mut dest = db();
    backup::load(&dest, &json!({"data":copy})).unwrap();
    let snap = query::snapshot(&dest, &req).unwrap();
    assert_eq!(snap["report"]["profit"], 13350);
    assert_eq!(snap["report"]["cash"], 50100);
    assert_eq!(snap["channels"].as_array().unwrap().len(), 2);
    assert_eq!(balance(&dest), (610, 51850));
    let history = query::history(&dest, &req).unwrap();
    let row = &history["rows"][0];
    assert_eq!(row["item"], "VIP Pass");
    commit(&mut dest, json!({"kind":"reverse","sale":row["id"],"token":"r","day":"2026-12-30","stamp":4,"confirmed":true,"note":"Batal","label":"JS-6"})).unwrap();
    assert_eq!(balance(&dest), (700, 58600));
    let snap = query::snapshot(&dest, &req).unwrap();
    let gig = snap["channels"]
        .as_array()
        .unwrap()
        .iter()
        .find(|v| v["channel"] == "gig")
        .unwrap();
    assert_eq!(gig["cost"], 0);
    assert_eq!(gig["cash"], 0);
    assert_eq!(snap["report"]["profit"], 12000);
    let mut loss = sale("loss", 90, 100, 7000, 700, 7600);
    loss["day"] = json!("2026-12-30");
    loss["rate"] = json!(90000);
    loss["channel"] = json!("gig");
    loss["item"] = json!("Pass");
    loss["game"] = json!("Game");
    loss["recipient"] = json!("Kasir");
    commit(&mut dest, loss).unwrap();
    assert_eq!(
        query::snapshot(&dest, &req).unwrap()["report"]["profit"],
        11400
    );
    assert_eq!(balance(&dest), (600, 51000));
}

#[test]
fn archive_excludes_private_legacy_settings() {
    let raw = json!({"preferences":{"pin":"private-pin","apiKey":"private-key"},
        "salesTransactions":[{"saleType":"robux","saleDate":"2026-12-01",
          "robuxAmount":1,"paidAmount":120,"customerWhatsapp":"private-number"}]});
    let filtered = backup::archive_rows(&raw).unwrap();
    assert!(!filtered.to_string().contains("private"));
    assert_eq!(filtered["salesTransactions"][0]["paidAmount"], 120);
}
#[test]
fn fifo_idempotency_and_reversal() {
    let mut c = db();
    assert_eq!(balance(&c), (0, 0));
    commit(&mut c, buy("a", 100, 10000)).unwrap();
    commit(&mut c, buy("b", 100, 12000)).unwrap();
    let v = sale("s", 150, 150, 21000, 200, 16000);
    commit(&mut c, v.clone()).unwrap();
    commit(&mut c, v).unwrap();
    assert_eq!(balance(&c), (50, 6000));
    let mut cancel = json!({"kind":"reverse","sale":3,"token":"r","day":"2026-12-29","stamp":4,"confirmed":true,"note":"Batal","label":"JS-3"});
    commit(&mut c, cancel.clone()).unwrap();
    cancel["token"] = json!("r2");
    assert!(commit(&mut c, cancel).is_err());
    assert_eq!(balance(&c), (200, 22000));
}
#[test]
fn no_partial_writes() {
    let mut c = db();
    commit(&mut c, buy("a", 700, 70000)).unwrap();
    for mut v in [
        sale("s", 500, 750, 70000, 700, 75000),
        sale("s", 500, 600, 55000, 600, 60000),
        sale("s", 500, 600, 55000, 700, 60000),
    ] {
        v["confirmed"] = json!(false);
        assert!(commit(&mut c, v).is_err());
        assert_eq!(balance(&c), (700, 70000));
    }
    let v = sale("s", 500, 600, 55000, 700, 60000);
    assert_eq!(ledger::quote(&c, &v).unwrap()["profit"], -5000);
    commit(&mut c, v).unwrap();
    assert_eq!(balance(&c), (100, 10000));
}
#[test]
fn rounding() {
    let mut c = db();
    commit(&mut c, buy("a", 3, 100)).unwrap();
    for (i, cost) in [33, 34, 33].into_iter().enumerate() {
        commit(
            &mut c,
            sale(&format!("s{i}"), 1, 1, 140, 3 - i as i64, cost),
        )
        .unwrap();
    }
    assert_eq!(balance(&c), (0, 0));
}
#[test]
fn archive_roundtrip() {
    let mut c = db();
    commit(&mut c, profile()).unwrap();
    commit(&mut c, buy("b", 700, 70000)).unwrap();
    commit(&mut c, sale("s", 500, 450, 63000, 700, 45000)).unwrap();
    let mut v = json!({"data":backup::export(&c).unwrap()});
    let mut dest = db();
    backup::load(&dest, &v).unwrap();
    assert_eq!(balance(&dest), (250, 25000));
    v["data"]["operations"][2]["qty"] = json!(701);
    {
        let t = dest.transaction().unwrap();
        assert!(backup::load(&t, &v).is_err());
    }
    assert_eq!(balance(&dest), (250, 25000));
}
#[test]
fn legacy_reconciliation() {
    let mut v = json!({"day":"2026-12-29","stamp":2,"data":{"app":"jufa_store","schemaVersion":4,"preferences":{},"stockBatches":[{"sourceName":"A","initialRobux":500,"remainingRobux":200,"soldRobux":300,"personalUsedRobux":0,"loanAmount":0,"totalCost":50000}],"salesTransactions":[{"saleType":"robux","saleDate":"2026-12-20","robuxAmount":300}],"personalUsages":[]}});
    let c = db();
    backup::load(&c, &v).unwrap();
    assert_eq!(balance(&c), (200, 20000));
    v["data"]["stockBatches"][0]["remainingRobux"] = json!(201);
    assert!(backup::load(&db(), &v).is_err());
}
#[test]
fn persistence() {
    let p = std::env::temp_dir().join(format!(
        "jufa-test-{}-{}.db",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_nanos()
    ));
    let path = p.to_str().unwrap();
    dispatch(path, &profile().to_string()).unwrap();
    dispatch(path, &buy("one", 700, 70000).to_string()).unwrap();
    dispatch(path, &sale("two", 500, 450, 63000, 700, 45000).to_string()).unwrap();
    let snap = json!({"kind":"snapshot","day":"2026-12-29","from":"2026-12-01","to":"2026-12-31"});
    let r: V = serde_json::from_str(&dispatch(path, &snap.to_string()).unwrap()).unwrap();
    assert_eq!(r["report"]["profit"], 18000);
    assert_eq!(r["weekly"][0]["cash"], 63000);
    assert_eq!(r["end"], 250);
    let v = json!({"kind":"history","filter":"difference","search":"JS-3","offset":0,"from":"2026-12-01","to":"2026-12-31"});
    let rows: V = serde_json::from_str(&dispatch(path, &v.to_string()).unwrap()).unwrap();
    assert_eq!(rows["rows"][0]["qty"], -450);
    std::fs::remove_file(p).unwrap();
}

#[test]
fn restore_is_atomic_and_preview_does_not_write() {
    let file = std::env::temp_dir().join(format!(
        "jufa-restore-{}-{}.db",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_nanos()
    ));
    let path = file.to_str().unwrap();
    dispatch(path, &profile().to_string()).unwrap();
    dispatch(path, &buy("x", 40, 4000).to_string()).unwrap();
    let backup: V = serde_json::from_str(&dispatch(path, r#"{"kind":"export"}"#).unwrap()).unwrap();
    dispatch(path, &buy("y", 10, 1200).to_string()).unwrap();
    let mut req = json!({"kind":"inspect","stamp":10,"data":backup});
    dispatch(path, &req.to_string()).unwrap();
    let current = || balance(&jufa_storage::open(path).unwrap());
    assert_eq!(current(), (50, 5200));
    req["kind"] = json!("restore");
    dispatch(path, &req.to_string()).unwrap();
    assert_eq!(current(), (40, 4000));
    let safe = format!("{path}.before-10");
    assert_eq!(balance(&jufa_storage::open(&safe).unwrap()), (50, 5200));
    std::fs::remove_file(safe).unwrap();
    std::fs::remove_file(file).unwrap();
}

#[test]
fn legacy_history_is_not_counted_twice() {
    let c = db();
    let v = json!({"day":"2026-12-29","stamp":2,"data":{"app":"jufa_store","schemaVersion":4,"preferences":{},"stockBatches":[{"sourceName":"A","initialRobux":500,"remainingRobux":200,"soldRobux":300,"personalUsedRobux":0,"loanAmount":0,"totalCost":50000}],"salesTransactions":[{"saleType":"robux","saleDate":"2026-12-22T15:00:00","robuxAmount":300,"paidAmount":42000,"costAmount":30000}],"personalUsages":[]}});
    backup::load(&c, &v).unwrap();
    let req = json!({"day":"2026-12-29","from":"2026-12-01","to":"2026-12-31","filter":"legacy","search":"","offset":0});
    assert_eq!(query::history(&c, &req).unwrap()["rows"][0]["cash"], 42000);
    assert_eq!(query::snapshot(&c, &req).unwrap()["report"]["cash"], 0);
}

#[test]
fn personal_use_does_not_increase_sales() {
    let mut c = db();
    commit(&mut c, buy("b", 100, 10000)).unwrap();
    commit(&mut c,json!({"kind":"use","qty":30,"day":"2026-12-29","stamp":1,"label":"Item avatar","note":"","token":"use"})).unwrap();
    let req = json!({"day":"2026-12-29","from":"2026-12-01","to":"2026-12-31"});
    let v = query::snapshot(&c, &req).unwrap();
    assert_eq!(v["report"]["cash"], 0);
    assert_eq!(v["stock"], 70);
}

#[test]
fn android_profile_changes_survive_restore() {
    let mut c = db();
    commit(&mut c, profile()).unwrap();
    let mut edit = profile();
    edit["token"] = json!("update");
    edit["stamp"] = json!(1798601980);
    edit["rate"] = json!(140000);
    commit(&mut c, edit.clone()).unwrap();
    let archive = backup::export(&c).unwrap();
    let new_db = db();
    backup::load(&new_db, &json!({"data":archive})).unwrap();
    let req = json!({"day":"2026-12-29","from":"2026-12-01","to":"2026-12-31"});
    assert_eq!(query::snapshot(&new_db, &req).unwrap()["profile"], edit);
    edit["token"] = json!("not-allowed");
    edit["pin"] = json!("blocked");
    assert!(commit(&mut c, edit).is_err());
}

#[test]
fn preserve_exact_invoice_with_rounded_rate() {
    let mut c = db();
    commit(&mut c, buy("a", 7000, 700000)).unwrap();
    let mut v = sale("s", 7000, 7000, 980001, 7000, 700000);
    v["invoice"] = json!(980001);
    assert_eq!(ledger::quote(&c, &v).unwrap()["diff"], 0);
    commit(&mut c, v).unwrap();
    assert_eq!(balance(&c), (0, 0));
}

#[test]
fn zero_balance_does_not_allow_overwriting_the_archive() {
    let c = db();
    let mut input = json!({"day":"2026-12-29","stamp":1,"data":{"app":"jufa_store","schemaVersion":4,
        "stockBatches":[{"sourceName":"A","initialRobux":10,"remainingRobux":0,"soldRobux":10,
            "personalUsedRobux":0,"loanAmount":0,"totalCost":1000}],"personalUsages":[],
        "salesTransactions":[{"saleType":"robux","saleDate":"2026-12-28","robuxAmount":10}]}});
    assert_eq!(backup::load(&c, &input).unwrap()["entries"], 0);
    let before = backup::export(&c).unwrap();
    input["data"]["salesTransactions"][0]["saleDate"] = json!("2026-12-20");
    assert!(backup::load(&c, &input).is_err());
    assert_eq!(backup::export(&c).unwrap(), before);
}

#[test]
fn dates_and_future_restore_are_checked_before_commit() {
    for invalid in [
        "2025-02-29",
        "2026-00-20",
        "2026-04-31",
        "2026-+1-01",
        "2026-01-+1",
        "2026-12-00",
    ] {
        assert!(day(invalid).is_err());
    }
    assert!(day("2024-02-29").is_ok());
    let mut c = db();
    commit(&mut c, profile()).unwrap();
    let mut opening = buy("s", 100, 10000);
    opening["kind"] = json!("opening");
    opening["loan"] = json!(5000);
    opening["due"] = json!("2026-12-28");
    assert!(commit(&mut c, opening).is_err());
    let data =
        json!({"app":"com.jufastore.app","format":1,"operations":[profile(),buy("a",100,10000)]});
    let tx = c.transaction().unwrap();
    assert!(backup::load(&tx, &json!({"day":"2026-12-28","data":data})).is_err());
    tx.rollback().unwrap();
    assert_eq!(balance(&c), (0, 0));
}

#[test]
fn reversal_across_months_preserves_each_period() {
    let mut c = db();
    commit(&mut c, buy("a", 100, 10000)).unwrap();
    commit(&mut c, sale("s", 40, 40, 5600, 100, 4000)).unwrap();
    commit(
        &mut c,
        json!({"kind":"reverse","sale":2,"day":"2027-01-01","stamp":4,"token":"r",
        "confirmed":true,"label":"JS-2","note":"Dikembalikan"}),
    )
    .unwrap();
    let dec = query::snapshot(
        &c,
        &json!({"day":"2027-01-01","from":"2026-12-01","to":"2026-12-31"}),
    )
    .unwrap();
    let jan = query::snapshot(
        &c,
        &json!({"day":"2027-01-01","from":"2027-01-01","to":"2027-01-31"}),
    )
    .unwrap();
    assert_eq!(dec["report"]["profit"], 1600);
    assert_eq!(dec["end"], 60);
    assert_eq!(jan["start"], dec["end"]);
    assert_eq!(jan["end"], 100);
    assert_eq!(jan["report"]["profit"], -1600);
    assert_eq!(jan["today"]["cash"], -5600);
    assert_eq!(balance(&c), (100, 10000));
}

#[test]
fn reused_operation_id_with_changed_data_is_rejected() {
    let mut c = db();
    commit(&mut c, buy("same", 100, 10000)).unwrap();
    assert!(commit(&mut c, buy("same", 200, 20000)).is_err());
    assert_eq!(balance(&c), (100, 10000));
    let duplicate = buy("x", 100, 10000);
    let tx = c.transaction().unwrap();
    assert!(backup::load(
        &tx,
        &json!({"data":{"app":"com.jufastore.app","format":1,
        "operations":[profile(),duplicate,duplicate]}})
    )
    .is_err());
    tx.rollback().unwrap();
    assert_eq!(balance(&c), (100, 10000));
}

#[test]
fn drift_upgrade_preserves_original_and_outstanding_loans() {
    let path = std::env::temp_dir().join(format!(
        "jufa-drift-{}-{}.sqlite",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_nanos()
    ));
    let old = Connection::open(&path).unwrap();
    old.execute_batch("
        PRAGMA user_version=5;
        CREATE TABLE stock_batches(id,source_name,initial_robux,remaining_robux,sold_robux,
            personal_used_robux,total_cost,buy_rate,funding_source,personal_amount,loan_amount,
            is_loan_paid,due_date,loan_date,purchase_date,notes,revenue_generated,is_remainder_input);
        CREATE TABLE sales_transactions(id,sale_type,product_name,roblox_username,robux_amount,
            sell_rate,total_price,cost_amount,profit_amount,payment_status,paid_amount,customer_whatsapp,
            notes,duration_label,expiry_date,sale_date);
        CREATE TABLE personal_usages(id,robux_amount,purpose,batch_id,usage_date);
        INSERT INTO stock_batches VALUES
            (1,'A',500,200,290,10,50000,100,'loan',0,50000,0,1700000000,NULL,1690000000,NULL,0,0),
            (2,'B',100,0,100,0,12000,120,'loan',0,12000,0,1700000000,NULL,1690000000,NULL,0,0);
        INSERT INTO personal_usages VALUES(1,10,'Uji',1,1690000000);
        INSERT INTO sales_transactions VALUES(1,'robux','Robux','A',390,150,58500,41000,17500,'paid',58500,NULL,NULL,NULL,NULL,1690000000);
    ").unwrap();
    drop(old);
    let bytes = std::fs::read(&path).unwrap();
    let raw = legacy::read(&path, &json!({"profileName":"Kasir","sellRate":125.5})).unwrap();
    assert_eq!(std::fs::read(&path).unwrap(), bytes);
    std::fs::remove_file(path).unwrap();
    let mut c = db();
    let input = json!({"day":"2026-12-29","stamp":2,"data":raw});
    let preview = c.transaction().unwrap();
    assert_eq!(
        backup::load(&preview, &input).unwrap()["outstanding"],
        62000
    );
    preview.rollback().unwrap();
    assert_eq!(balance(&c), (0, 0));
    backup::load(&c, &input).unwrap();
    assert_eq!(balance(&c), (200, 20000));
    let copy = db();
    let archive = backup::export(&c).unwrap();
    assert_eq!(archive["operations"][1]["rate"], 125500);
    let result = backup::load(&copy, &json!({"data":archive})).unwrap();
    assert_eq!(result["outstanding"], 62000);
    assert_eq!(balance(&copy), (200, 20000));
    assert!(backup::load(&copy, &input).is_err());
}
