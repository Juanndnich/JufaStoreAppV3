//! Rupiah and Robux are integral. Rates use thousandths of one rupiah.
pub type Result<T> = std::result::Result<T, String>;
pub const MAX: i64 = 999_999_999_999;
fn rounded(n: i128, d: i64) -> Result<i64> {
    if d <= 0 || n < 0 {
        return Err("Nilai tidak valid".into());
    }
    i64::try_from((n + i128::from(d / 2)) / i128::from(d))
        .ok()
        .filter(|v| *v <= MAX)
        .ok_or("Nilai terlalu besar".into())
}
pub fn price(q: i64, rate: i64) -> Result<i64> {
    if q <= 0 || rate <= 0 {
        return Err("Isi jumlah dan rate positif".into());
    }
    rounded(i128::from(q) * i128::from(rate), 1000)
}
pub fn rate(q: i64, cash: i64) -> Result<i64> {
    rounded(i128::from(cash) * 1000, q)
}
pub fn budget(cash: i64, rate: i64) -> Result<i64> {
    if rate <= 0 || cash < 0 {
        return Err("Periksa anggaran dan rate".into());
    }
    let q = i128::from(cash) * 1000 / i128::from(rate);
    if q > i128::from(MAX) {
        return Err("Jumlah terlalu besar".into());
    }
    Ok(q as i64)
}
pub fn share(value: i64, take: i64, available: i64) -> Result<i64> {
    if take <= 0 || take > available || value < 0 {
        return Err("Alokasi stok tidak valid".into());
    }
    rounded(i128::from(value) * i128::from(take), available)
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn simulations() {
        assert_eq!(price(500, 140000), Ok(70000));
        assert_eq!(rate(500, 70000), Ok(140000));
        assert_eq!(budget(70050, 140000), Ok(500));
        assert_eq!(share(100, 1, 3), Ok(33));
        assert_eq!(share(67, 1, 2), Ok(34));
        assert!(price(i64::MAX, 10000).is_err());
        assert!(rate(0, 120).is_err());
    }
}
