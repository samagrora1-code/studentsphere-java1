# StudentSphere (Java Servlets + JSP + MySQL)

Resource exchange for students plus a PG and hostel finder with a map.

Needs: JDK 11+, Maven 3.6+, MySQL 8, Apache Tomcat 9 (not 10, which uses a different servlet package).

## Setup
1. Create the database and a dedicated user (change the password):
   mysql -u root -p < db/schema.sql
   mysql -u root -p -e "CREATE USER 'studentsphere'@'localhost' IDENTIFIED BY 'CHANGE_ME'; GRANT ALL ON studentsphere.* TO 'studentsphere'@'localhost';"
2. Set these environment variables before starting Tomcat:
   DB_URL  (default jdbc:mysql://localhost:3306/studentsphere?serverTimezone=UTC)
   DB_USER (default root)
   DB_PASS (default empty)
3. Build: mvn clean package
4. Copy target/studentsphere.war into Tomcat's webapps folder and start Tomcat.
5. Open http://localhost:8080/studentsphere/

## How it fits together
- db/schema.sql: tables users, items, stays, plus sample rows
- Db.java: JDBC helper (one connection per query, fine for a project; use a pool for real traffic)
- Passwords.java: salted PBKDF2 hashes, no plain-text passwords
- AppFilter.java: UTF-8 and a CSRF token check on every POST
- HomeServlet, ItemsServlet, StaysServlet, AuthServlets: the pages and forms
- WEB-INF/jsp: the pages (header and footer included on each)
- static/map.js: Leaflet map, browser geolocation, click to set a location

## Before real use
- Serve over HTTPS and add <secure>true</secure> to the cookie-config in web.xml.
- Contact numbers show only to logged-in users.
- The map and photos load from the internet (cdnjs, OpenStreetMap, Unsplash).

## Deploy with Docker (Render, Railway, Fly.io and similar)
1. Push this folder to a GitHub repository (pom.xml, Dockerfile and start.sh at the top level).
2. Create a MySQL database with a hosting provider. Run db/schema.sql on it
   (if the provider gives you a ready-made database, skip the first two lines: CREATE DATABASE and USE).
3. Create a web service from the repo using the Dockerfile.
4. Set environment variables: DB_URL, DB_USER, DB_PASS (use the values your database provider shows).
   Many cloud databases need TLS, so DB_URL may need &sslMode=REQUIRED at the end.
5. Deploy. The site is then at the root URL (no /studentsphere path).
6. On HTTPS, add <secure>true</secure> inside <cookie-config> in web.xml.

## Photos
Each item or stay can have up to 4 photos. upload.js shrinks them in the browser and the server
stores them in the `photos` table (MEDIUMBLOB), because free hosts wipe local files on every redeploy.
Existing databases need the `photos` table from db/schema.sql (run that CREATE TABLE once).

## Owners, deleting and admin
- "List your PG" (/stays/new): name, owner, mobile, area, address, map location, up to 4 photos.
- Delete buttons show on a listing for the user who created it, and on every listing for an admin.
- Make an admin by running in the database: UPDATE users SET is_admin = 1 WHERE email = 'you@example.com';
  then log out and log in again.
- Existing databases need: ALTER TABLE stays ADD COLUMN owner_name VARCHAR(80) NULL;
  ALTER TABLE stays ADD COLUMN address VARCHAR(200) NULL;
  ALTER TABLE users ADD COLUMN is_admin INT NOT NULL DEFAULT 0;

## Home page gallery
home.jsp has a photo gallery (arrows, thumbnails, auto-advance, click to enlarge) and photo category tiles.
The sample pictures are drawings in static/samples/*.svg. Replace any file with your own photo of the same
name (keep the .svg name in home.jsp in sync, or change the file names in home.jsp).

## Owner email
"List your PG" has an optional owner email, shown (as a mailto link) only to logged-in visitors.
Existing databases: ALTER TABLE stays ADD COLUMN owner_email VARCHAR(120) NULL;

## Design (Stage 2)
Blue-and-white theme in static/style.css, logo in static/logo.svg, Lucide icons loaded from jsDelivr.
Drop a licensed campus photo at src/main/webapp/static/img/hero-campus.jpg to replace the hero picture
(until then a drawing is shown). Optional env var SUPPORT_EMAIL shows a contact email in the footer.

## Sharing options (Stage 3)
Each PG can offer 1, 2 and/or 3 sharing, each with its own monthly rent, security deposit (DECIMAL),
refundable or not, optional conditions and available beds (table stay_rooms). Older PGs have no rows there, so
their cards show the old rent with "Security deposit: Not Provided". Existing databases: run db/migration_stage3.sql
one statement at a time.

## Sharing options, final form
Per option: monthly rent, number of rooms available, room description (required); security deposit,
refund policy and conditions are optional. Details page: /stays/view?id=ID. Editing a PG is not supported yet.


## PG Finder redesign update

This update adds a professional PG details layout, a Leaflet map on each PG details page, map/list switching on the PG Finder, location-based directions and distance, additional PG search filters, professional homepage/resource category photo assets, and optional owner-provided property rules and FAQs. Existing PG listings and room-sharing records are preserved.

### Database migration

Before deploying this update to an existing TiDB database, back up the database and run `db/migration_pg_finder_upgrade.sql` once against the `studentsphere` database. It adds nullable `property_rules` and `faq` columns to `stays`; existing rows are not deleted or overwritten. Fresh installations should use the updated `db/schema.sql`.

### Map and image notes

PG map markers use the coordinates already saved for each listing. The owner listing form continues to use the map picker to select coordinates. Nearby-place shortcuts open Google Maps searches; they do not claim that a nearby place or distance has been independently verified. The new homepage/category images are generated photo-style illustrations for category presentation, not photographs of a specific listed property. Actual PG listing photos continue to come from owner uploads.
