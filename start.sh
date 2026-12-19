#!/bin/sh
# Use the PORT the host provides (default 8080)
sed -i "s/port=\"8080\"/port=\"${PORT:-8080}\"/" /usr/local/tomcat/conf/server.xml
sed -i 's/port="8005"/port="-1"/' /usr/local/tomcat/conf/server.xml
exec catalina.sh run
