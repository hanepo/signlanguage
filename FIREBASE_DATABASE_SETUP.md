# Firebase Realtime Database Setup Guide

## ⚠️ IMPORTANT: Enable Database First

The app is trying to connect to Firebase Realtime Database, but it's not enabled yet. Here's how to fix it:

---

## 🔧 Step-by-Step Setup

### 1. **Go to Firebase Console**
Visit: https://console.firebase.google.com/

### 2. **Select Your Project**
Click on: **signlink-840fb**

### 3. **Navigate to Realtime Database**
- In the left sidebar, click **"Build"**
- Click **"Realtime Database"**

### 4. **Create Database**
- Click the **"Create Database"** button
- Choose a location (select the closest to Malaysia):
  - Recommended: **singapore-southeast1** or **asia-southeast1**
- Click **"Next"**

### 5. **Set Security Rules**
For development/testing, start with **TEST MODE**:

```json
{
  "rules": {
    ".read": "auth != null",
    ".write": "auth != null"
  }
}
```

**Explanation:**
- `.read` and `.write` require authentication
- Users can only read/write when logged in
- Good for development and your use case

Click **"Enable"**

### 6. **Verify Database URL**
After creation, you should see:
- Database URL: `https://signlink-840fb-default-rtdb.firebaseio.com`
- Status: **Active**

---

## 🔐 Security Rules (Optional - Production)

For production, use more restrictive rules:

```json
{
  "rules": {
    "lessons": {
      ".read": "auth != null",
      ".write": "false"  // Only admin can write
    },
    "bim_signs": {
      ".read": "auth != null",
      ".write": "false"  // Only admin can write
    },
    "users": {
      "$uid": {
        ".read": "auth != null && auth.uid == $uid",
        ".write": "auth != null && auth.uid == $uid"
      }
    }
  }
}
```

**Explanation:**
- `lessons` and `bim_signs` → Read-only for users
- `users/{uid}` → Each user can only access their own data

---

## ✅ After Setup

Once database is enabled, **restart the app**:

```bash
flutter run
```

**Expected Console Output:**
```
✅ Firebase initialized successfully
📡 Database URL: https://signlink-840fb-default-rtdb.firebaseio.com
Initializing database with default data...
Database initialization complete!
```

**In Firebase Console, you should see:**
```
signlink-840fb-default-rtdb
├── lessons/
│   ├── lesson_001
│   ├── lesson_002
│   ├── lesson_003
│   ├── lesson_004
│   └── lesson_005
└── bim_signs/
    ├── bim_001
    ├── bim_002
    ├── ...
    └── bim_010
```

---

## 🐛 Troubleshooting

### Error: "Firebase Database connection was forcefully killed"
**Solution:** Database not enabled yet. Follow steps 1-5 above.

### Error: "Permission denied"
**Solution:** Check security rules. For testing, use:
```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```
⚠️ **WARNING:** This allows anyone to read/write. Only for testing!

### Error: "Database already exists"
**Solution:** Your database is already created. Just update the security rules in the "Rules" tab.

---

## 📱 Testing the App

### 1. **Check Database Connection**
Run the app and look for:
```
✅ Firebase initialized successfully
📡 Database URL: https://signlink-840fb-default-rtdb.firebaseio.com
```

### 2. **Verify Data Seeding**
- Open Firebase Console → Realtime Database
- You should see `lessons/` and `bim_signs/` nodes
- Check that 5 lessons and 10 signs are present

### 3. **Test Real-Time Updates**
- In Firebase Console, edit a lesson title
- Watch the Home Screen → **Should update automatically!**

### 4. **Test Progress Tracking**
- Complete a lesson (when feature is added)
- Check Firebase: `users/{userId}/progress/lesson_001`
- Should see completion status

---

## 🎯 Quick Start Commands

```bash
# Stop the app (if running)
Ctrl+C

# Clear Flutter cache (optional)
flutter clean

# Get dependencies
flutter pub get

# Run the app
flutter run

# Hot reload (while app is running)
Press 'r'

# Hot restart (while app is running)
Press 'R'
```

---

## 📊 Current Database URL

Your database URL is:
```
https://signlink-840fb-default-rtdb.firebaseio.com
```

This is already configured in `lib/main.dart` ✅

---

## 🚀 Next Steps

After enabling the database:

1. ✅ **Restart the app** - Database will auto-seed
2. ✅ **Verify in Firebase Console** - Check data is there
3. ✅ **Test live updates** - Edit data in console, see it update in app
4. ✅ **Test sign recognition** - Use camera to detect BIM signs
5. ✅ **Track progress** - Complete lessons, check Firebase

---

## 📞 Need Help?

If you encounter issues:

1. **Check Firebase Console** → Realtime Database → Data
2. **Check App Console** → Look for Firebase errors
3. **Verify authentication** → Make sure user is logged in
4. **Check security rules** → Temporary: Set to `.read: true, .write: true` for testing

**Your database should now be LIVE!** 🎉
