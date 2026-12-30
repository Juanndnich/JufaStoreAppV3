PRAGMA application_id=1247102529;
PRAGMA user_version=1;
CREATE TABLE operations(
 seq INTEGER PRIMARY KEY,
 token TEXT NOT NULL UNIQUE,
 payload TEXT NOT NULL
) STRICT;
CREATE TABLE entries(
 id INTEGER PRIMARY KEY REFERENCES operations(seq),
 kind TEXT NOT NULL CHECK(kind IN ('stock','use','sale','reverse','repay','opening')),
 day TEXT NOT NULL,
 stamp INTEGER NOT NULL,
 label TEXT NOT NULL,
 note TEXT NOT NULL,
 ordered INTEGER NOT NULL,
 rate INTEGER NOT NULL,
 expected INTEGER NOT NULL,
 delta INTEGER NOT NULL,
 cash INTEGER NOT NULL,
 cost INTEGER NOT NULL,
 original INTEGER UNIQUE REFERENCES entries(id)
) STRICT;
CREATE INDEX activity_date ON entries(day DESC,id DESC);
CREATE TABLE batches(
 id INTEGER PRIMARY KEY REFERENCES entries(id),
 initial INTEGER NOT NULL CHECK(initial>0),
 available INTEGER NOT NULL CHECK(available BETWEEN 0 AND initial),
 basis INTEGER NOT NULL CHECK(basis>=0),
 balance INTEGER NOT NULL CHECK(balance BETWEEN 0 AND basis),
 loan INTEGER NOT NULL CHECK(loan BETWEEN 0 AND basis),
 due TEXT NOT NULL,
 repaid INTEGER UNIQUE REFERENCES entries(id)
) STRICT;
CREATE TABLE allocations(
 entry INTEGER NOT NULL REFERENCES entries(id),
 batch INTEGER NOT NULL REFERENCES batches(id),
 qty INTEGER NOT NULL CHECK(qty>0),
 cost INTEGER NOT NULL CHECK(cost>=0),
 revenue INTEGER NOT NULL CHECK(revenue>=0),
 PRIMARY KEY(entry,batch)
) STRICT;
CREATE TABLE profile(id INTEGER PRIMARY KEY CHECK(id=1), body TEXT NOT NULL) STRICT;
CREATE TABLE legacy(id INTEGER PRIMARY KEY CHECK(id=1), body TEXT NOT NULL) STRICT;
