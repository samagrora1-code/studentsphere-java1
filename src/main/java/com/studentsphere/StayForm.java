package com.studentsphere;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.stream.Collectors;
import javax.servlet.http.HttpServletRequest;

/** Reads and checks the PG form. Used by both "List your PG" and "Edit PG". */
final class StayForm {
    static final Set<String> KINDS = Set.of("PG Boys", "PG Girls", "PG Co-ed", "Hostel Boys", "Hostel Girls");
    static final List<String> FACILITIES = List.of("Wi-Fi", "Food", "Laundry", "Parking", "Housekeeping", "Water Supply", "Security", "Study Area");
    private static final BigDecimal MAX_RENT = new BigDecimal("1000000"), MAX_DEPOSIT = new BigDecimal("10000000");

    String error;
    String name, owner, phone, email, area, address, college, description, notes, rules, kind, mapsLink, facilities;
    Double lat, lng;
    int legacyRent;
    final List<Map<String, Object>> rooms = new ArrayList<>();   // sharing, rent, rooms, description, deposit, refundable, conditions, images
    List<byte[]> images = new ArrayList<>();                     // new property photos

    private static BigDecimal money(String v) {
        if (v.isEmpty() || v.length() > 12) return null;
        try { return new BigDecimal(v).setScale(2, RoundingMode.HALF_UP); } catch (NumberFormatException e) { return null; }
    }

    static StayForm parse(HttpServletRequest req) {
        StayForm f = new StayForm();
        f.name = Web.str(req, "name"); f.owner = Web.str(req, "owner"); f.phone = Web.str(req, "phone");
        f.email = Web.str(req, "email").toLowerCase();
        f.area = Web.str(req, "area"); f.address = Web.str(req, "address"); f.kind = Web.str(req, "kind");
        f.college = Web.str(req, "college"); f.description = Web.str(req, "description");
        f.notes = Web.str(req, "notes"); f.rules = Web.str(req, "rules"); f.mapsLink = Web.str(req, "maplink");
        f.lat = Web.dblOrNull(Web.str(req, "newLat")); f.lng = Web.dblOrNull(Web.str(req, "newLng"));

        String error = null;
        if (f.name.isEmpty() || f.name.length() > 120) error = "Enter the PG name (up to 120 characters).";
        else if (f.owner.isEmpty() || f.owner.length() > 80) error = "Enter the owner's name (up to 80 characters).";
        else if (!f.phone.matches("\\d{10}")) error = "Enter a 10-digit mobile number.";
        else if (!f.email.isEmpty() && (f.email.length() > 120 || !f.email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+"))) error = "Enter a valid email, or leave it empty.";
        else if (f.area.isEmpty() || f.area.length() > 80) error = "Enter the area, for example HSR Layout.";
        else if (f.address.length() > 200) error = "The address is too long (200 characters at most).";
        else if (f.college.length() > 120) error = "The college name is too long (120 characters at most).";
        else if (f.notes.length() > 500) error = "The nearby places note is too long (500 characters at most).";
        else if (f.rules.length() > 1000) error = "The property rules are too long (1000 characters at most).";
        else if (f.description.length() > 1000) error = "The description is too long (1000 characters at most).";
        else if (!KINDS.contains(f.kind)) error = "Choose a valid type.";
        else if (f.mapsLink.length() > 500) error = "The Google Maps link is too long.";
        else if (!f.mapsLink.isEmpty() && !MapsLink.isGoogleMapsLink(f.mapsLink)) error = "Enter a valid Google Maps link that starts with https://";

        if (error == null && !StaysServlet.validPoint(f.lat, f.lng) && !f.mapsLink.isEmpty()) {
            double[] c = MapsLink.coordinates(f.mapsLink);
            if (c != null) { f.lat = c[0]; f.lng = c[1]; }
        }
        if (error == null && !StaysServlet.validPoint(f.lat, f.lng)) {
            error = f.mapsLink.isEmpty() ? "Click the map to mark the PG location."
                : "Could not read a location from that link. Open it in your browser, copy the full address, or click the map instead.";
        }

        if (error == null) {
            String[] picked = req.getParameterValues("sharing");
            if (picked == null || picked.length == 0) error = "Choose at least one sharing option.";
            else {
                Set<String> seen = new HashSet<>();
                for (String p : picked) {
                    if (!Set.of("1", "2", "3").contains(p) || !seen.add(p)) { error = "Invalid sharing option."; break; }
                    String label = p + " Sharing";
                    BigDecimal rent = money(Web.str(req, "rent" + p));
                    Integer count = Web.intOrNull(Web.str(req, "rooms" + p));
                    String desc = Web.str(req, "roomdesc" + p);
                    String depositRaw = Web.str(req, "deposit" + p);
                    BigDecimal deposit = depositRaw.isEmpty() ? null : money(depositRaw);
                    String refund = Web.str(req, "refundable" + p), cond = Web.str(req, "conditions" + p);
                    if (rent == null || rent.signum() <= 0 || rent.compareTo(MAX_RENT) > 0) { error = "Enter a valid monthly rent for " + label + "."; break; }
                    if (count == null || count < 0 || count > 500) { error = "Enter the number of rooms available for " + label + " (0 or more, whole number)."; break; }
                    if (desc.isEmpty() || desc.length() > 500) { error = "Add a room description for " + label + " (up to 500 characters)."; break; }
                    if (!depositRaw.isEmpty() && (deposit == null || deposit.signum() < 0 || deposit.compareTo(MAX_DEPOSIT) > 0)) { error = "The security deposit for " + label + " is not valid."; break; }
                    if (!refund.isEmpty() && !refund.equals("Refundable") && !refund.equals("Non-refundable")) { error = "Choose refundable or non-refundable for " + label + "."; break; }
                    if (cond.length() > 300) { error = "Deposit conditions for " + label + " are too long (300 characters at most)."; break; }
                    List<byte[]> roomImages;
                    try { roomImages = Images.parseAll(req.getParameterValues("roomimage" + p), 2); }
                    catch (IllegalArgumentException e) { error = e.getMessage(); break; }
                    Map<String, Object> room = new LinkedHashMap<>();
                    room.put("images", roomImages);
                    room.put("sharing", Integer.valueOf(p));
                    room.put("rent", rent);
                    room.put("rooms", count);
                    room.put("description", desc);
                    room.put("deposit", deposit);
                    room.put("refundable", deposit == null || refund.isEmpty() ? null : refund);
                    room.put("conditions", deposit == null || cond.isEmpty() ? null : cond);
                    f.rooms.add(room);
                }
            }
        }
        if (error == null) {
            try { f.images = Images.parseAll(req.getParameterValues("image")); }
            catch (IllegalArgumentException e) { error = e.getMessage(); }
        }
        if (error == null) {
            String[] fs = req.getParameterValues("facility");
            Set<String> chosen = fs == null ? Set.of() : new HashSet<>(Arrays.asList(fs));
            f.facilities = FACILITIES.stream().filter(chosen::contains).collect(Collectors.joining(","));
            f.legacyRent = f.rooms.stream().map(r -> (BigDecimal) r.get("rent")).min(Comparator.naturalOrder()).get()
                                  .setScale(0, RoundingMode.CEILING).intValue();
        }
        f.error = error;
        return f;
    }

    /** Values to show again in the form after an error (same names as the form fields). */
    static Map<String, String> echo(HttpServletRequest req) {
        Map<String, String> m = new LinkedHashMap<>();
        for (Map.Entry<String, String[]> e : req.getParameterMap().entrySet()) {
            String k = e.getKey();
            if (k.equals("csrf") || k.equals("image") || k.startsWith("roomimage") || k.equals("removePhoto")) continue;
            if (e.getValue().length > 0 && e.getValue()[0] != null) m.put(k, e.getValue()[0]);
        }
        String[] sh = req.getParameterValues("sharing"), fa = req.getParameterValues("facility");
        m.put("picked", "," + (sh == null ? "" : String.join(",", sh)) + ",");
        m.put("facs", "," + (fa == null ? "" : String.join(",", fa)) + ",");
        return m;
    }

    private static void put(Map<String, String> m, String key, Object v) {
        if (v == null) return;
        m.put(key, v instanceof BigDecimal ? ((BigDecimal) v).stripTrailingZeros().toPlainString() : String.valueOf(v));
    }

    /** Values from the database, for the edit form. */
    @SuppressWarnings("unchecked")
    static Map<String, String> fromStay(Map<String, Object> s) {
        Map<String, String> m = new LinkedHashMap<>();
        put(m, "name", s.get("name")); put(m, "owner", s.get("owner_name")); put(m, "phone", s.get("phone"));
        put(m, "email", s.get("owner_email")); put(m, "kind", s.get("kind")); put(m, "area", s.get("area"));
        put(m, "address", s.get("address")); put(m, "college", s.get("nearby_college")); put(m, "description", s.get("description"));
        put(m, "notes", s.get("nearby_notes")); put(m, "rules", s.get("rules")); put(m, "maplink", s.get("maps_link"));
        put(m, "newLat", s.get("lat")); put(m, "newLng", s.get("lng"));
        m.put("facs", "," + (s.get("facilities") == null ? "" : s.get("facilities")) + ",");
        StringBuilder picked = new StringBuilder(",");
        for (Map<String, Object> r : (List<Map<String, Object>>) s.get("rooms")) {
            int n = ((Number) r.get("sharing")).intValue();
            picked.append(n).append(',');
            put(m, "rent" + n, r.get("rent")); put(m, "rooms" + n, r.get("rooms_available"));
            put(m, "roomdesc" + n, r.get("room_description")); put(m, "deposit" + n, r.get("deposit"));
            put(m, "refundable" + n, r.get("deposit_refundable")); put(m, "conditions" + n, r.get("deposit_conditions"));
        }
        m.put("picked", picked.toString());
        return m;
    }
}
