#!/bin/bash
# ============================================================
#  build.sh — One-command compile + deploy for FoodApp
#
#  Usage:
#    chmod +x build.sh          (first time only)
#    ./build.sh                 (every time you change Java)
#
#  What it does:
#    1. Creates WEB-INF/classes/ if missing
#    2. Compiles all Java files with correct classpath
#    3. Copies WebContent/ to Tomcat's webapps/foodapp/
#    4. Restarts Tomcat
# ============================================================

set -e   # stop on first error

# ─── CONFIGURATION — Edit these two paths ────────────────────
TOMCAT_HOME="$HOME/tomcat"
MYSQL_JAR="WebContent/WEB-INF/lib/mysql-connector-java-8.0.33.jar"
# ─────────────────────────────────────────────────────────────

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║   🍕  FoodApp Build & Deploy Script      ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Step 1: Verify Tomcat exists
if [ ! -d "$TOMCAT_HOME" ]; then
  echo "❌ Tomcat not found at: $TOMCAT_HOME"
  echo "   Update TOMCAT_HOME in this script."
  exit 1
fi

SERVLET_JAR="$TOMCAT_HOME/lib/servlet-api.jar"
if [ ! -f "$SERVLET_JAR" ]; then
  echo "❌ servlet-api.jar not found at: $SERVLET_JAR"
  exit 1
fi

# Step 2: Verify MySQL JAR
if [ ! -f "$MYSQL_JAR" ]; then
  echo "❌ MySQL JDBC JAR not found at: $MYSQL_JAR"
  echo "   Download from https://mvnrepository.com/artifact/mysql/mysql-connector-java"
  echo "   and place it at: $MYSQL_JAR"
  exit 1
fi

# Step 3: Create classes output directory
echo "📁 Creating output directory..."
mkdir -p WebContent/WEB-INF/classes

# Step 4: Compile all Java source files
echo "⚙️  Compiling Java files..."
javac \
  -cp "$MYSQL_JAR:$SERVLET_JAR" \
  -d WebContent/WEB-INF/classes \
  src/util/DBConnection.java \
  src/model/User.java \
  src/model/Food.java \
  src/model/Order.java \
  src/model/OrderItem.java \
  src/dao/UserDAO.java \
  src/dao/FoodDAO.java \
  src/dao/OrderDAO.java \
  src/controller/UserServlet.java \
  src/controller/FoodServlet.java \
  src/controller/OrderServlet.java

echo "✅ Compilation successful!"
echo ""

# Count compiled files
CLASS_COUNT=$(find WebContent/WEB-INF/classes -name "*.class" | wc -l | tr -d ' ')
echo "   → $CLASS_COUNT .class files generated"
echo ""

# Step 5: Stop Tomcat (ignore errors if not running)
echo "🛑 Stopping Tomcat..."
"$TOMCAT_HOME/bin/shutdown.sh" 2>/dev/null || true
sleep 2

# Step 6: Deploy — copy WebContent to webapps/foodapp
echo "🚀 Deploying to Tomcat..."
DEPLOY_DIR="$TOMCAT_HOME/webapps/foodapp"

# Remove old deployment
rm -rf "$DEPLOY_DIR"

# Copy fresh build
cp -r WebContent "$DEPLOY_DIR"

echo "✅ Deployed to: $DEPLOY_DIR"
echo ""

# Step 7: Start Tomcat
echo "▶️  Starting Tomcat..."
chmod +x "$TOMCAT_HOME/bin/startup.sh"
"$TOMCAT_HOME/bin/startup.sh"

echo ""
echo "═══════════════════════════════════════════"
echo "✅  BUILD & DEPLOY COMPLETE!"
echo ""
echo "   🌐  Open:  http://localhost:8080/foodapp/"
echo "   📋  Logs:  tail -f $TOMCAT_HOME/logs/catalina.out"
echo "   🔑  Admin: admin@foodapp.com / admin123"
echo "═══════════════════════════════════════════"
echo ""
