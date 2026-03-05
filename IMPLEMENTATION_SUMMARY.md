# Implementation Summary: Three-Status Survey System

## Overview

Successfully implemented a three-status survey system (TERSIMPAN, TERKIRIM, TERVERIFIKASI) with comprehensive CRUD permission rules based on user roles and survey status.

## Status Flow

```
TERSIMPAN (Draft) → TERKIRIM (Submitted) → TERVERIFIKASI (Verified)
```

- **One-way flow**: Surveys cannot return to previous statuses
- **Status transitions** are controlled by specific actions (submit, verify)

---

## Changes Made

### 1. **Survey Model** (`lib/models/survey_model.dart`)

✅ Added support for `TERVERIFIKASI` status
✅ Added getter methods for status checking:

- `isDraft` - checks if status is TERSIMPAN
- `isSubmitted` - checks if status is TERKIRIM
- `isVerified` - checks if status is TERVERIFIKASI

✅ Added permission helper methods:

- `canEdit()` - Only TERSIMPAN can be edited
- `canDelete()` - Based on status and user role
- `canSubmit()` - TERSIMPAN → TERKIRIM (owner or admin)
- `canVerify()` - TERKIRIM → TERVERIFIKASI (admin only)

✅ Improved `statusText` getter to display proper labels

---

### 2. **API Configuration** (`lib/config/api_config.dart`)

✅ Added verify endpoint:

```dart
static String surveyVerify(int id) => '/api/survey/$id/verify';
```

---

### 3. **Survey Service** (`lib/services/survey_service.dart`)

✅ Added `verifySurvey()` method for admin verification
✅ Updated `getSurveyStats()` to include verified count

---

### 4. **Survey Provider** (`lib/providers/survey_provider.dart`)

✅ Added `_verifiedCount` state variable
✅ Added `verifySurvey()` method with error handling
✅ Updated `fetchStats()` to track verified surveys

---

### 5. **Survey Card Widget** (`lib/widgets/survey_card.dart`)

✅ Updated `_buildStatusBadge()` to handle three statuses with color coding:

- **TERSIMPAN** (Draft) - Orange
- **TERKIRIM** (Submitted) - Blue
- **TERVERIFIKASI** (Verified) - Green

---

### 6. **Survey List Screen** (`lib/screens/surveyor/survey_list_screen.dart`)

✅ Added import for `AuthProvider`
✅ Added "Terverifikasi" filter chip
✅ Updated delete button logic to use `canDelete()` permission method
✅ Now checks user role (admin/owner) before showing delete option

---

### 7. **Survey Detail Screen** (`lib/screens/surveyor/survey_detail_screen.dart`)

✅ Added import for `AuthProvider`
✅ Added `_verifySurvey()` method with confirmation dialog
✅ Refactored `build()` method to check permissions dynamically
✅ Created `_buildAppBarActions()` method:

- Shows Edit button only for TERSIMPAN
- Shows Delete button based on permissions

✅ Created `_buildBottomBar()` method:

- Shows "Kirim Survey" button for TERSIMPAN status
- Shows "Verifikasi Survey" button for TERKIRIM status (admin only)
- No action button for TERVERIFIKASI (final state)

---

### 8. **Admin Home Screen** (`lib/screens/admin/admin_home_screen.dart`)

✅ Updated survey filter chips to include "Terverifikasi"
✅ Changed filter values from 'DRAFT'/'SUBMITTED' to 'TERSIMPAN'/'TERKIRIM'/'TERVERIFIKASI'
✅ Updated `_getFilteredSurveys()` to handle all three statuses
✅ Added verified surveys stat card to dashboard
✅ Dashboard now displays three statistics: Draft, Terkirim, and Terverifikasi

---

### 9. **Dashboard Stats Model** (`lib/models/dashboard_stats_model.dart`)

✅ Added `surveysVerified` field
✅ Updated `fromJson()` to parse verified count from backend

---

## Permission Matrix

### TERSIMPAN (Draft)

| Action | Surveyor (Owner) | Surveyor (Non-owner) | Admin  |
| ------ | ---------------- | -------------------- | ------ |
| View   | ✅ Yes           | ❌ No                | ✅ Yes |
| Edit   | ✅ Yes           | ❌ No                | ✅ Yes |
| Delete | ✅ Yes           | ❌ No                | ✅ Yes |
| Submit | ✅ Yes           | ❌ No                | ❌ No  |

### TERKIRIM (Submitted)

| Action | Surveyor (Owner) | Surveyor (Non-owner) | Admin  |
| ------ | ---------------- | -------------------- | ------ |
| View   | ✅ Yes           | ❌ No                | ✅ Yes |
| Edit   | ❌ No            | ❌ No                | ❌ No  |
| Delete | ❌ No            | ❌ No                | ✅ Yes |
| Verify | ❌ No            | ❌ No                | ✅ Yes |

### TERVERIFIKASI (Verified)

| Action | Surveyor (Owner) | Surveyor (Non-owner) | Admin  |
| ------ | ---------------- | -------------------- | ------ |
| View   | ✅ Yes           | ❌ No                | ✅ Yes |
| Edit   | ❌ No            | ❌ No                | ❌ No  |
| Delete | ❌ No            | ❌ No                | ❌ No  |

🔒 **TERVERIFIKASI is a protected final state - nobody can delete or modify**

---

## UI/UX Improvements

### Status Badges

- Clear visual distinction with color coding
- Consistent across all screens (list, detail, admin)

### Action Buttons

- Context-aware buttons based on status and permissions
- Clear confirmation dialogs for critical actions (submit, verify, delete)
- Descriptive messages explaining consequences

### Filter System

- All screens (surveyor and admin) have consistent filters
- Four filter options: Semua, Draft, Terkirim, Terverifikasi

---

## Backend Requirements

The backend API should implement:

### 1. **POST /api/survey/:id/verify**

- Admin only endpoint
- Validates survey is in TERKIRIM status
- Changes status to TERVERIFIKASI
- Returns success/error response

### 2. **Updated Stats Endpoint**

Response should include:

```json
{
  "surveys": {
    "total": 100,
    "draft": 20,
    "submitted": 50,
    "verified": 30
  }
}
```

### 3. **Validation Rules**

- Prevent editing surveys with status ≠ TERSIMPAN
- Prevent deleting TERVERIFIKASI surveys
- Enforce role-based permissions

---

## Testing Checklist

### As Surveyor:

- ✅ Create new survey (auto status TERSIMPAN)
- ✅ Edit own draft survey
- ✅ Delete own draft survey
- ✅ Submit own draft survey
- ✅ View own submitted survey (no edit/delete buttons)
- ✅ View own verified survey (read-only)
- ❌ Cannot verify any survey
- ❌ Cannot delete submitted/verified surveys

### As Admin:

- ✅ View all surveys (any status)
- ✅ Edit any draft survey
- ✅ Delete any draft survey
- ✅ Delete submitted surveys
- ✅ Submit any draft survey
- ✅ Verify submitted surveys
- ✅ View dashboard with three status counts
- ❌ Cannot delete verified surveys
- ❌ Cannot edit submitted/verified surveys

---

## Files Modified

1. `lib/models/survey_model.dart`
2. `lib/config/api_config.dart`
3. `lib/services/survey_service.dart`
4. `lib/providers/survey_provider.dart`
5. `lib/widgets/survey_card.dart`
6. `lib/screens/surveyor/survey_list_screen.dart`
7. `lib/screens/surveyor/survey_detail_screen.dart`
8. `lib/screens/admin/admin_home_screen.dart`
9. `lib/models/dashboard_stats_model.dart`

---

## Next Steps

1. **Backend Integration**: Ensure backend API supports the verify endpoint
2. **Testing**: Test all permission scenarios with real users
3. **Error Handling**: Verify error messages are displayed properly
4. **UI Polish**: Consider adding tooltips or info icons explaining status meanings
5. **Notifications**: Consider adding push notifications when surveys are verified

---

## Notes

- All permission checks use helper methods from SurveyModel for consistency
- Auth provider context is used to get current user role and ID
- Error handling is consistent across all operations
- UI provides clear feedback for all actions
