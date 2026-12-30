package com.jufastore.mobile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import org.json.JSONObject;
import uniffi.jufa_bindings.Jufa_bindingsKt;
import uniffi.jufa_bindings.StoreException;

// Run against the compiled Android Kotlin classes and the desktop Rust library.
// No emulator, Android context, external accounts or real transaction data required.
public final class BridgeCheck {
    private static JSONObject call(Path path, String request) throws Exception {
        return new JSONObject(Jufa_bindingsKt.execute(path.toString(), request));
    }

    private static void expect(boolean valid, String message) {
        if (!valid) throw new AssertionError(message);
    }

    private static void expectUnreadable(byte[] archive, String password) {
        try {
            Archive.INSTANCE.open(archive, password);
            throw new AssertionError("Invalid backup accepted");
        } catch (Exception expected) {
            // Android and desktop providers may surface different validation exceptions.
        }
    }

    public static void main(String[] args) throws Exception {
        Path dir = Files.createTempDirectory("jufa-bridge-");
        Path db = dir.resolve("training.db");
        String snapshot = """
            {"kind":"snapshot","day":"2026-12-29","from":"2026-12-01","to":"2026-12-31"}
            """;
        try {
            expect(call(db,snapshot).getLong("stock")==0, "Initial balance");
            var setup = """
                {"kind":"profile","store":"Demo","owner":"Uji","threshold":100,
                 "rate":140000,"font":"Inter","theme":"Gelap","alerts":true,
                 "phone":"","bio":"","token":"profile","stamp":1798601980}
                """;
            call(db,setup);
            call(db,"""
                {"kind":"stock","day":"2026-12-29","stamp":1,"token":"batch",
                 "qty":700,"cost":70000,"label":"Uji","note":"","loan":0,"due":""}
                """);
            var quote = new JSONObject("""
                {"kind":"quote","day":"2026-12-29","qty":600,"ordered":500,
                 "cash":55000,"rate":140000}
                """);
            var preview = call(db,quote.toString());
            expect(preview.getLong("profit")==-5000,"Loss on overdelivery");
            var command = quote.put("kind","sale").put("quotedStock",preview.getLong("stock"))
                .put("quotedCost",preview.getLong("cost")).put("label","Demo")
                .put("note","Uji internal").put("stamp",2).put("token","sale");
            boolean rejected=false;
            try { call(db,command.toString()); }
            catch (StoreException.Invalid error) { rejected=error.getReason().contains("Konfirmasi"); }
            expect(rejected,"Unconfirmed loss must be rejected");
            String sale=command.put("confirmed",true).toString();
            call(db,sale);
            call(db,sale);
            expect(call(db,snapshot).getLong("stock")==100,"Exactly one deduction");
            var original=call(db,"{\"kind\":\"export\"}");
            String secret=UUID.randomUUID().toString();
            byte[] encrypted=Archive.INSTANCE.encrypt(original.toString().getBytes(StandardCharsets.UTF_8),secret);
            var restored=Archive.INSTANCE.open(encrypted,secret);
            expect(restored.getJSONArray("operations").length()==3,"Backup round trip");
            expectUnreadable(encrypted, secret + "-wrong");
            byte[] damaged=encrypted.clone();
            damaged[damaged.length-1] ^= 1;
            expectUnreadable(damaged, secret);
            expectUnreadable(java.util.Arrays.copyOf(encrypted, 12), secret);
            expectUnreadable(original.toString().getBytes(StandardCharsets.UTF_8), secret);
            var inspect=new JSONObject().put("kind","inspect").put("data",restored);
            expect(call(db,inspect.toString()).getLong("stock")==100,"Restore preview");
            expect(call(db,snapshot).getJSONObject("report").getLong("profit")==-5000,"Report");
            var cancel = new JSONObject().put("kind","reverse").put("sale",3)
                .put("token","cancel").put("label","JS-3").put("note","Koreksi")
                .put("day","2026-12-29").put("stamp",3).put("confirmed",true);
            call(db,cancel.toString());
            expect(call(db,snapshot).getLong("stock")==700,"Stock after cancellation");
            expect(call(db,inspect.toString()).getLong("stock")==100,"Preview saved stock");
            expect(call(db,snapshot).getLong("stock")==700,"Preview leaves live data intact");
            call(db,inspect.put("kind","restore").put("stamp",4).toString());
            expect(call(db,snapshot).getLong("stock")==100,"Restore saved stock");
            expect(call(db,snapshot).getJSONObject("report").getLong("profit")==-5000,"Restore report");
            System.out.println("PASS  Kotlin / UniFFI / Rust / SQLite / encrypted backup");
        } finally {
            Files.deleteIfExists(dir.resolve("training.db.before-4"));
            Files.deleteIfExists(db);
            Files.deleteIfExists(dir);
        }
    }
}
