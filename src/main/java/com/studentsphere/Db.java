package com.studentsphere;

import java.sql.*;
import java.util.*;

/** Small JDBC helper. Rows come back as maps so JSP can read ${row.column}. */
public final class Db {
    public static final String ITEMS =
        "SELECT id, user_id, name, category, item_type AS type, item_condition AS cond, price, phone, description, area, lat, lng, "
        + "(SELECT COUNT(*) FROM photos p WHERE p.owner_type = 'item' AND p.owner_id = items.id) AS photo_count, "
        + "(SELECT CAST(GROUP_CONCAT(p.id ORDER BY p.pos) AS CHAR) FROM photos p WHERE p.owner_type = 'item' AND p.owner_id = items.id) AS photo_ids "
        + "FROM items";
    public static final String STAYS =
        "SELECT id, user_id, name, owner_name, owner_email, area, address, nearby_college, description, nearby_notes, maps_link, rules, "
        + "facilities, kind, rent, lat, lng, phone, "
        + "(SELECT COUNT(*) FROM photos p WHERE p.owner_type = 'stay' AND p.room_id IS NULL AND p.owner_id = stays.id) AS photo_count, "
        + "(SELECT CAST(GROUP_CONCAT(p.id ORDER BY p.pos) AS CHAR) FROM photos p WHERE p.owner_type = 'stay' AND p.room_id IS NULL AND p.owner_id = stays.id) AS photo_ids, "
        + "COALESCE((SELECT MIN(r.rent) FROM stay_rooms r WHERE r.stay_id = stays.id), stays.rent) AS min_rent "
        + "FROM stays";

    static {
        try { Class.forName("com.mysql.cj.jdbc.Driver"); }
        catch (ClassNotFoundException e) { throw new ExceptionInInitializerError(e); }
    }

    private Db() {}

    private static String env(String key, String fallback) {
        String v = System.getenv(key);
        return v == null || v.isEmpty() ? fallback : v;
    }

    private static Connection open() throws SQLException {
        Properties props = new Properties();
        props.setProperty("user", env("DB_USER", "root"));
        props.setProperty("password", env("DB_PASS", ""));
        props.setProperty("characterEncoding", "UTF-8"); // text is sent and read as UTF-8
        return DriverManager.getConnection(
            env("DB_URL", "jdbc:mysql://localhost:3306/studentsphere?serverTimezone=UTC"), props);
    }

    private static void bind(PreparedStatement st, Object[] params) throws SQLException {
        for (int i = 0; i < params.length; i++) st.setObject(i + 1, params[i]);
    }

    public static List<Map<String, Object>> query(String sql, Object... params) {
        try (Connection c = open(); PreparedStatement st = c.prepareStatement(sql)) {
            bind(st, params);
            try (ResultSet rs = st.executeQuery()) {
                ResultSetMetaData md = rs.getMetaData();
                List<Map<String, Object>> rows = new ArrayList<>();
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    for (int i = 1; i <= md.getColumnCount(); i++) row.put(md.getColumnLabel(i), rs.getObject(i));
                    rows.add(row);
                }
                return rows;
            }
        } catch (SQLException e) {
            throw new IllegalStateException(e);
        }
    }

    /** Runs an INSERT and returns the new row id. */
    public static long insert(String sql, Object... params) {
        try (Connection c = open(); PreparedStatement st = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bind(st, params);
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                if (rs.next()) return rs.getLong(1);
            }
            throw new IllegalStateException("No id returned");
        } catch (SQLException e) {
            throw new IllegalStateException(e);
        }
    }

    public static int update(String sql, Object... params) {
        try (Connection c = open(); PreparedStatement st = c.prepareStatement(sql)) {
            bind(st, params);
            return st.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException(e);
        }
    }
}
