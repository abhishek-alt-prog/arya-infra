#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────
# Arya's Learning System — Mac Mini MongoDB Setup
# Run this on the Mac Mini that hosts MongoDB.
# ──────────────────────────────────────────────────────────────
set -euo pipefail

echo "🦉 Arya's Learning System — MongoDB Setup"
echo "=========================================="
echo ""

# 1. Check if Homebrew is installed
if ! command -v brew &>/dev/null; then
    echo "❌ Homebrew not found. Install it first:"
    echo '   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
fi
echo "✅ Homebrew found"

# 2. Install MongoDB Community Edition via Homebrew
echo ""
echo "📦 Installing MongoDB Community Edition..."
brew tap mongodb/brew 2>/dev/null || true
brew install mongodb-community@7.0 2>/dev/null || echo "   (already installed)"
echo "✅ MongoDB installed"

# 3. Start MongoDB service
echo ""
echo "🚀 Starting MongoDB service..."
brew services start mongodb-community@7.0
echo "✅ MongoDB is running"

# 4. Wait for MongoDB to be ready
echo ""
echo "⏳ Waiting for MongoDB to be ready..."
for i in {1..10}; do
    if mongosh --quiet --eval "db.adminCommand('ping')" &>/dev/null; then
        echo "✅ MongoDB is ready!"
        break
    fi
    sleep 1
done

# 5. Create the arya_learning database and initial collections
echo ""
echo "📋 Setting up arya_learning database..."
mongosh --quiet <<'EOF'
use arya_learning;

// Create collections with schema hints
db.createCollection("children");
db.createCollection("courses");
db.createCollection("lessons");
db.createCollection("assessment_results");
db.createCollection("progress");
db.createCollection("rewards");

// Create indexes for common queries
db.children.createIndex({ "name": 1 });
db.courses.createIndex({ "childId": 1, "subject": 1 }, { unique: true });
db.lessons.createIndex({ "childId": 1, "subject": 1, "sequenceOrder": 1 });
db.lessons.createIndex({ "courseId": 1 });
db.lessons.createIndex({ "childId": 1, "status": 1 });
db.assessment_results.createIndex({ "childId": 1, "subject": 1 });
db.assessment_results.createIndex({ "lessonId": 1 });
db.progress.createIndex({ "childId": 1, "subject": 1, "topicName": 1 }, { unique: true });
db.rewards.createIndex({ "childId": 1, "type": 1 });

print("✅ Database and indexes created successfully!");
print("");
print("Collections:");
db.getCollectionNames().forEach(function(name) {
    print("  - " + name);
});
EOF

# 6. Show connection info
echo ""
echo "=========================================="
echo "🎉 MongoDB setup complete!"
echo ""
echo "Connection details:"
echo "  URI:      mongodb://localhost:27017/arya_learning"
echo "  Database: arya_learning"
echo ""
echo "Update the BFF config (application.yml) with your Mac Mini's IP:"
LOCAL_IP=$(ipconfig getifaddr en0 2>/dev/null || echo "unknown")
echo "  spring.data.mongodb.uri: mongodb://${LOCAL_IP}:27017/arya_learning"
echo ""
echo "To allow connections from other machines on the network,"
echo "edit /opt/homebrew/etc/mongod.conf and set:"
echo "  net.bindIp: 0.0.0.0"
echo "Then restart: brew services restart mongodb-community@7.0"
echo "=========================================="
