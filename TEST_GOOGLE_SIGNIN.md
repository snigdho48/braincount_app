# Google Sign-In Testing Guide

## Quick Test Steps

### 1. Clean and Rebuild
```bash
cd braincount
flutter clean
flutter pub get
flutter run
```

### 2. Test Google Sign-In
1. Open the app
2. Tap "Login with Google" button
3. Select your Google account
4. Grant permissions

### 3. Check Logs

Look for these debug messages in the console:

**Success Flow:**
```
Starting Google Sign-In...
Google account selected: your-email@gmail.com
Google ID Token received, sending to backend...
[GoogleSignIn] Sending token length: 800-1200
[GoogleSignIn] Response: {...}
Backend response received: {success: true, token: ..., user: {...}}
```

**If Error Occurs:**
```
Error: Google ID token is null
OR
[GoogleSignIn] API ERROR: ...
OR
Google Sign-In Error: ...
```

## Common Issues & Solutions

### Issue 1: "ApiException: 10 (DEVELOPER_ERROR)"
**Cause**: Missing SHA-1 or Firebase not configured
**Solution**: 
- Get SHA-1: `keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android`
- Add SHA-1 to Firebase Console → Project Settings → SHA certificates
- Wait 5-10 minutes for changes to propagate

### Issue 2: "ID token is null"
**Cause**: OAuth consent screen not configured
**Solution**:
1. Go to Google Cloud Console
2. APIs & Services → OAuth consent screen
3. Complete setup and add test users

### Issue 3: Backend returns error
**Cause**: Backend API issue
**Check**: 
- Backend server is running
- Check backend logs for errors
- Verify `/api/auth/google-signin/` endpoint is accessible

### Issue 4: Account picker doesn't show
**Cause**: Already signed in to Google
**Solution**: Code already handles this by calling `signOut()` first

## What to Share if It Doesn't Work

1. **Flutter Console Logs** - All debug messages
2. **Error Modal Text** - Exact error message shown
3. **Backend Logs** - Any errors from Django server
4. **Android Logs** - Filter by "GoogleSignIn" or "braincount"

## Current Configuration Status

✅ `google-services.json` - Present
✅ `build.gradle` - Google Services plugin enabled
✅ Backend API - Implemented
✅ Frontend Code - Ready with debug logs
✅ Error Handling - Improved

## Next Steps

1. Test the sign-in flow
2. Share the logs if there's an issue
3. We'll fix based on specific error messages

