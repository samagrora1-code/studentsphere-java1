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
Photos for items and stays are resized in the browser (upload.js) and stored in the database
(column `image`, type MEDIUMBLOB), because free hosts wipe local files on every redeploy.
Existing databases need two one-time changes (run each on its own):
  ALTER TABLE test.items ADD COLUMN image MEDIUMBLOB NULL;
  ALTER TABLE test.stays ADD COLUMN image MEDIUMBLOB NULL;
