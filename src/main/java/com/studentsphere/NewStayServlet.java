package com.studentsphere;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.stream.Collectors;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** "List your PG": details, facilities, 1/2/3 sharing options with rent and deposit, map location, photos. */
@WebServlet("/stays/new")
public class NewStayServlet extends HttpServlet {
    private static final Set<String> KINDS = Set.of("PG Boys", "PG Girls", "PG Co-ed", "Hostel Boys", "Hostel Girls");
    private static final List<String> FACILITIES = List.of("Wi-Fi", "Food", "Laundry", "Parking", "Housekeeping", "Water Supply", "Security", "Study Area");
    private static final BigDecimal MAX_RENT = new BigDecimal("1000000"), MAX_DEPOSIT = new BigDecimal("10000000");

    private static BigDecimal money(String v) {
        if (v.isEmpty() || v.length() > 12) return null;
        try { return new BigDecimal(v).setScale(2, RoundingMode.HALF_UP); } catch (NumberFormatException e) { return null; }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        if (Web.user(req) == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        Web.view(req, res, "stay-new");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        String name = Web.str(req, "name"), owner = Web.str(req, "owner"), phone = Web.str(req, "phone");
        String email = Web.str(req, "email").toLowerCase();
        String area = Web.str(req, "area"), address = Web.str(req, "address"), kind = Web.str(req, "kind");
        String college = Web.str(req, "college"), description = Web.str(req, "description");
        String propertyRules = Web.str(req, "propertyRules"), faq = Web.str(req, "faq");
        Double lat = Web.dblOrNull(Web.str(req, "newLat")), lng = Web.dblOrNull(Web.str(req, "newLng"));

        String error = null;
        if (name.isEmpty() || name.length() > 120) error = "Enter the PG name (up to 120 characters).";
        else if (owner.isEmpty() || owner.length() > 80) error = "Enter the owner's name (up to 80 characters).";
        else if (!phone.matches("\\d{10}")) error = "Enter a 10-digit mobile number.";
        else if (!email.isEmpty() && (email.length() > 120 || !email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+"))) error = "Enter a valid email, or leave it empty.";
        else if (area.isEmpty() || area.length() > 80) error = "Enter the area, for example HSR Layout.";
        else if (address.length() > 200) error = "The address is too long (200 characters at most).";
        else if (college.length() > 120) error = "The college name is too long (120 characters at most).";
        else if (description.length() > 1000) error = "The description is too long (1000 characters at most).";
        else if (propertyRules.length() > 1000) error = "Property rules are too long (1000 characters at most).";
        else if (faq.length() > 2000) error = "FAQs are too long (2000 characters at most).";
        else if (!KINDS.contains(kind)) error = "Choose a valid type.";
        else if (!StaysServlet.validPoint(lat, lng)) error = "Click the map to mark the PG location.";

        List<Map<String, Object>> rooms = new ArrayList<>();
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
                    Map<String, Object> room = new LinkedHashMap<>();
                    room.put("sharing", Integer.valueOf(p));
                    room.put("rent", rent);
                    room.put("rooms", count);
                    room.put("description", desc);
                    room.put("deposit", deposit);
                    room.put("refundable", deposit == null || refund.isEmpty() ? null : refund);
                    room.put("conditions", deposit == null || cond.isEmpty() ? null : cond);
                    rooms.add(room);
                }
            }
        }

        List<byte[]> images = new ArrayList<>();
        if (error == null) {
            try { images = Images.parseAll(req.getParameterValues("image")); }
            catch (IllegalArgumentException e) { error = e.getMessage(); }
        }
        if (error != null) { req.setAttribute("error", error); Web.view(req, res, "stay-new"); return; }

        String[] fs = req.getParameterValues("facility");
        Set<String> chosen = fs == null ? Set.of() : new HashSet<>(Arrays.asList(fs));
        String facilities = FACILITIES.stream().filter(chosen::contains).collect(Collectors.joining(","));
        int legacyRent = rooms.stream().map(r -> (BigDecimal) r.get("rent")).min(Comparator.naturalOrder()).get()
                              .setScale(0, RoundingMode.CEILING).intValue();

        long id = Db.insert("INSERT INTO stays (user_id, name, owner_name, owner_email, area, address, nearby_college, description, facilities, property_rules, faq, kind, rent, lat, lng, phone) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                            user.get("id"), name, owner, email.isEmpty() ? null : email, area,
                            address.isEmpty() ? null : address, college.isEmpty() ? null : college,
                            description.isEmpty() ? null : description, facilities.isEmpty() ? null : facilities,
                            propertyRules.isEmpty() ? null : propertyRules, faq.isEmpty() ? null : faq,
                            kind, legacyRent, lat, lng, phone);
        Rooms.save(id, rooms);
        Images.save("stay", id, images);
        res.sendRedirect(req.getContextPath() + "/stays");
    }
}
