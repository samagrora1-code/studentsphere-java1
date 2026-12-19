package com.studentsphere;

import java.sql.*;
import java.util.*;

/** Small JDBC helper. Rows come back as maps so JSP can read ${row.column}. */
public final class Db {
    public static final String ITEMS =
        "SELECT id, name, category, item_type AS type, item_condition AS cond, price, phone, IF(image IS NULL, 0, 1) AS has_image FROM items";
    public static final String STAYS =
        "SELECT id, name, area, kind, rent, lat, lng, phone, IF(image IS NULL, 0, 1) AS has_image FROM stays";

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
        return DriverManager.getConnection(
            env("DB_URL", "jdbc:mysql://localhost:3306/studentsphere?serverTimezone=UTC"),
            env("DB_USER", "root"), env("DB_PASS", ""));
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

    public static int update(String sql, Object... params) {
        try (Connection c = open(); PreparedStatement st = c.prepareStatement(sql)) {
            bind(st, params);
            return st.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException(e);
        }
    }
}
