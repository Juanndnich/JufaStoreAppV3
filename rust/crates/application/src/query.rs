use super::*;
use jufa_domain::{budget, price, rate};
pub(super) fn calculate(o: &V) -> Result<V> {
    let mut q = number(o, "qty")?;
    let mut r = number(o, "rate")?;
    let cash = number(o, "cash")?;
    let mode = field(o, "mode")?;
    match mode {
        "rate" => r = rate(q, cash)?,
        "budget" => q = budget(cash, r)?,
        "price" => (),
        _ => return Err("Mode tidak dikenal".into()),
    }
    let amount = if mode == "rate" { cash } else { price(q, r)? };
    Ok(json!({"qty":q,"rate":r,"cash":amount,"left":if mode=="budget"{cash-amount}else{0}}))
}
fn list(c: &Connection, sql: &str, args: impl rusqlite::Params) -> Result<Vec<V>> {
    let mut s = c.prepare(sql).map_err(error)?;
    let rows = s
        .query_map(args, |r| r.get::<_, String>(0))
        .map_err(error)?;
    rows.map(|v| {
        serde_json::from_str(&v.map_err(error)?).map_err(|_| "Data tidak dapat dibaca".into())
    })
    .collect()
}
pub(super) fn snapshot(c: &Connection, o: &V) -> Result<V> {
    let today = day(field(o, "day")?)?;
    let from = day(field(o, "from")?)?;
    let to = day(field(o, "to")?)?;
    let profile = list(c, "SELECT body FROM profile", [])?
        .pop()
        .unwrap_or(json!({}));
    let stock: i64 = c
        .query_row("SELECT ifnull(sum(available),0) FROM batches", [], |r| {
            r.get(0)
        })
        .map_err(error)?;
    let batches=list(c,"SELECT json_object('id',b.id,'label',e.label,'date',day,'qty',available,'initial',initial,'cost',basis,'left',balance,'loan',loan,'due',due,'paid',repaid IS NOT NULL) FROM batches b JOIN entries e ON b.id=e.id WHERE available>0 OR (loan>0 AND repaid IS NULL) ORDER BY day,b.id",[])?;
    let total = |start: &str, end: &str| -> Result<V> {
        let (revenue,cost,count):(i64,i64,i64)=c.query_row("SELECT ifnull(sum(cash),0),ifnull(sum(cost),0),count(*) FROM entries WHERE kind IN ('sale','reverse') AND day BETWEEN ? AND ?",[start,end],|r|Ok((r.get(0)?,r.get(1)?,r.get(2)?))).map_err(error)?;
        Ok(
            json!({"cash":revenue,"cost":cost,"profit":revenue.checked_sub(cost).ok_or("Laporan terlalu besar")?,"count":count}),
        )
    };
    let series=list(c,"SELECT json_object('day',day,'cash',sum(cash)) FROM entries WHERE kind IN ('sale','reverse') AND day BETWEEN date(?,'-6 days') AND ? GROUP BY day ORDER BY day",[today,today])?;
    let moves=list(c,"SELECT json_object('kind',kind,'qty',sum(delta)) FROM entries WHERE day BETWEEN ? AND ? GROUP BY kind",[from,to])?;
    // Resolve reversals through the original sale. Old commands have no channel.
    let channels = list(
        c,
        "SELECT json_object('channel',coalesce(o.payload->>'channel','regular'),
         'qty',-sum(e.delta),'cash',sum(e.cash),'cost',sum(e.cost),
         'count',sum(e.kind='sale'),'reversals',sum(e.kind='reverse'))
         FROM entries e JOIN operations o ON o.seq=coalesce(e.original,e.id)
         WHERE e.kind IN ('sale','reverse') AND e.day BETWEEN ? AND ?
         GROUP BY coalesce(o.payload->>'channel','regular') ORDER BY 1",
        [from, to],
    )?;
    let legacy: i64 = c
        .query_row("SELECT count(*) FROM legacy", [], |r| r.get(0))
        .map_err(error)?;
    let weekly=list(c,"SELECT json_object('period',min(3,(cast(substr(day,9,2) AS INTEGER)-1)/7),'cash',sum(cash)) FROM entries WHERE kind IN ('sale','reverse') AND day BETWEEN ? AND ? GROUP BY min(3,(cast(substr(day,9,2) AS INTEGER)-1)/7) ORDER BY 1",[from,to])?;
    let (start,end):(i64,i64)=c.query_row("SELECT coalesce(sum(CASE WHEN day<?1 THEN delta ELSE 0 END),0),coalesce(sum(delta),0) FROM entries WHERE day<=?2",[from,to],|r|Ok((r.get(0)?,r.get(1)?))).map_err(error)?;
    let initialized: bool = c
        .query_row("SELECT EXISTS(SELECT 1 FROM batches)", [], |r| r.get(0))
        .map_err(error)?;
    Ok(
        json!({"profile":profile,"stock":stock,"batches":batches,"series":series,"today":total(today,today)?,"report":total(from,to)?,"channels":channels,"moves":moves,"legacy":legacy,"start":start,"end":end,"weekly":weekly,"initialized":initialized}),
    )
}
pub(super) fn history(c: &Connection, o: &V) -> Result<V> {
    let kind = field(o, "filter")?;
    let text = field(o, "search")?;
    let start = day(field(o, "from")?)?;
    let end = day(field(o, "to")?)?;
    let offset = number(o, "offset")?;
    if kind == "legacy" {
        let rows=list(c,"SELECT json_object('kind','legacy','id',j.key+1,
          'day',substr(j.value->>'saleDate',1,10),'label',coalesce(j.value->>'robloxUsername','Robux'),
          'cash',j.value->>'paidAmount','cost',j.value->>'costAmount','qty',-(j.value->>'robuxAmount'),
          'note','Arsip Flutter. Pembayaran mengikuti bukti lama.')
          FROM legacy,json_each(legacy.body,'$.salesTransactions') j
          WHERE j.value->>'saleType'='robux' AND substr(j.value->>'saleDate',1,10) BETWEEN ?1 AND ?2
          AND instr(lower(coalesce(j.value->>'robloxUsername','Robux')),lower(?3))>0
          ORDER BY j.value->>'saleDate' DESC,j.key DESC LIMIT 100 OFFSET ?4",params![start,end,text,offset])?;
        return Ok(json!({"rows":rows}));
    }
    let rows=list(c,"SELECT json_object('id',id,'kind',kind,'day',day,'label',label,'note',note,'ordered',ordered,'rate',rate,'expected',expected,'qty',delta,'cash',cash,'cost',cost,'original',original,'reversed',EXISTS(SELECT 1 FROM entries AS x WHERE x.original=e.id),
 'channel',coalesce(o.payload->>'channel','regular'),'game',coalesce(o.payload->>'game',''),
 'item',coalesce(o.payload->>'item',''),'recipient',coalesce(o.payload->>'recipient',''))
 FROM entries e JOIN operations o ON o.seq=coalesce(e.original,e.id)
 WHERE day BETWEEN ?1 AND ?2 AND (?3='' OR kind=?3 OR (?3='stock' AND kind='opening') OR (?3='difference' AND kind='sale' AND (ordered!=-delta OR cash!=expected))
 OR (?3 IN ('visend','gig','regular') AND kind IN ('sale','reverse') AND coalesce(o.payload->>'channel','regular')=?3))
 AND (?4='' OR instr(lower(label||' '||note||' JS-'||id||' '||coalesce(o.payload->>'game','')||' '||coalesce(o.payload->>'item','')||' '||coalesce(o.payload->>'recipient','')),lower(?4))>0)
 ORDER BY day DESC,id DESC LIMIT 100 OFFSET ?5",params![start,end,kind,text,offset])?;
    Ok(json!({"rows":rows}))
}
