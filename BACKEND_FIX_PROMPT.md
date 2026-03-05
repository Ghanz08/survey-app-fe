# Backend Fix: Survey File Path Issue

## Problem Description

Ada bug di API survey untuk field `foto` dan `dokumen`. Response sekarang return path yang tidak bisa diakses dari frontend.

### Current Response (WRONG)

Endpoint: `GET /api/survey/:id`

```json
{
  "success": true,
  "message": {
    "id_survey": 6,
    "foto": "src/uploads/foto/compressed-foto-1770349332344-757597081.jpg",
    "dokumen": "/Users/ghanizulhusnibahri/dev/survey-backend/src/uploads/dokumen/dokumen-1770349332348-587868320.jpg"
  }
}
```

**Problems:**

1. `foto`: Return path relatif `src/uploads/...` (tidak accessible dari client)
2. `dokumen`: Return absolute server path `/Users/.../src/uploads/...` (expose server structure & tidak accessible)

### Expected Response (CORRECT)

```json
{
  "success": true,
  "message": {
    "id_survey": 6,
    "foto": "/uploads/foto/compressed-foto-1770349332344-757597081.jpg",
    "dokumen": "/uploads/dokumen/dokumen-1770349332348-587868320.jpg"
  }
}
```

Frontend akan akses via: `http://192.168.100.108:3000/uploads/foto/xxx.jpg`

---

## Fix Implementation

### Step 1: Buat Utility Function

**File:** `src/utils/fileHelper.js` (buat file baru)

```javascript
/**
 * Clean file path untuk response API
 * Convert server path menjadi URL path yang accessible
 */
function cleanFilePath(filePath) {
  if (!filePath || filePath === "") {
    return null;
  }

  // Remove absolute path: /Users/.../src/uploads/... -> /uploads/...
  if (filePath.includes("/src/uploads/")) {
    const uploadIndex = filePath.indexOf("/uploads/");
    return filePath.substring(uploadIndex);
  }

  // Remove relative path: src/uploads/... -> /uploads/...
  if (filePath.startsWith("src/uploads/")) {
    return "/" + filePath.substring(4); // Remove 'src/' prefix
  }

  // Already correct format /uploads/...
  if (filePath.startsWith("/uploads/")) {
    return filePath;
  }

  // Default: add /uploads/ prefix
  return "/uploads/" + filePath;
}

/**
 * Clean survey object sebelum send response
 */
function cleanSurveyResponse(survey) {
  if (!survey) return null;

  return {
    ...survey,
    foto: cleanFilePath(survey.foto),
    dokumen: cleanFilePath(survey.dokumen),
  };
}

/**
 * Clean array of surveys
 */
function cleanSurveysResponse(surveys) {
  if (!Array.isArray(surveys)) return [];
  return surveys.map((survey) => cleanSurveyResponse(survey));
}

module.exports = {
  cleanFilePath,
  cleanSurveyResponse,
  cleanSurveysResponse,
};
```

---

### Step 2: Update Survey Controller

**File:** `src/controllers/surveyController.js`

Tambahkan import di bagian atas:

```javascript
const {
  cleanSurveyResponse,
  cleanSurveysResponse,
} = require("../utils/fileHelper");
```

**Update GET /api/survey (List)**

```javascript
exports.getSurveys = async (req, res) => {
  try {
    // ... existing query logic ...

    const surveys = await Survey.findAll(/* query params */);

    // Clean paths sebelum return
    const cleanedSurveys = cleanSurveysResponse(surveys);

    return res.status(200).json({
      success: true,
      message: {
        surveys: cleanedSurveys,
        pagination: {
          /* ... */
        },
      },
    });
  } catch (error) {
    // ... error handling ...
  }
};
```

**Update GET /api/survey/:id (Detail)**

```javascript
exports.getSurveyById = async (req, res) => {
  try {
    const { id } = req.params;

    const survey = await Survey.findByPk(id, {
      include: [
        /* relations */
      ],
    });

    if (!survey) {
      return res.status(404).json({
        success: false,
        message: "Survey tidak ditemukan",
        errors: 404,
      });
    }

    // Clean paths sebelum return
    const cleanedSurvey = cleanSurveyResponse(survey.toJSON());

    return res.status(200).json({
      success: true,
      message: cleanedSurvey,
      data: "Survey berhasil diambil",
    });
  } catch (error) {
    // ... error handling ...
  }
};
```

**Update POST /api/survey (Create)**

```javascript
exports.createSurvey = async (req, res) => {
  try {
    // ... validation & file upload logic ...

    const newSurvey = await Survey.create({
      // ... data ...
      foto: req.files?.foto?.[0]?.path || null,
      dokumen: req.files?.dokumen?.[0]?.path || null,
    });

    // Clean paths sebelum return
    const cleanedSurvey = cleanSurveyResponse(newSurvey.toJSON());

    return res.status(201).json({
      success: true,
      message: "Survey berhasil dibuat",
      data: cleanedSurvey,
    });
  } catch (error) {
    // ... error handling ...
  }
};
```

**Update PUT /api/survey/:id (Update)**

```javascript
exports.updateSurvey = async (req, res) => {
  try {
    const { id } = req.params;

    // ... update logic ...

    await survey.update({
      // ... updated data ...
      foto: req.files?.foto?.[0]?.path || survey.foto,
      dokumen: req.files?.dokumen?.[0]?.path || survey.dokumen,
    });

    await survey.reload(); // Refresh dari database

    // Clean paths sebelum return
    const cleanedSurvey = cleanSurveyResponse(survey.toJSON());

    return res.status(200).json({
      success: true,
      message: "Survey berhasil diupdate",
      data: cleanedSurvey,
    });
  } catch (error) {
    // ... error handling ...
  }
};
```

---

### Step 3: Verify Static File Serving

**File:** `src/app.js` atau `src/server.js`

Pastikan ada config ini:

```javascript
const express = require("express");
const path = require("path");

const app = express();

// Serve static files dari folder uploads
app.use("/uploads", express.static(path.join(__dirname, "uploads")));

// Atau jika uploads di luar src folder:
// app.use('/uploads', express.static(path.join(__dirname, '../uploads')));
```

---

## Testing

### 1. Test Detail Endpoint

```bash
curl -X GET "http://192.168.100.108:3000/api/survey/6" \
  -H "Authorization: Bearer YOUR_TOKEN" | jq '.message | {foto, dokumen}'
```

**Expected output:**

```json
{
  "foto": "/uploads/foto/compressed-foto-xxx.jpg",
  "dokumen": "/uploads/dokumen/dokumen-xxx.jpg"
}
```

### 2. Test File Accessibility

```bash
curl -I "http://192.168.100.108:3000/uploads/foto/compressed-foto-xxx.jpg"
```

**Expected:** HTTP 200 OK

### 3. Test di Browser

Buka: `http://192.168.100.108:3000/uploads/foto/compressed-foto-xxx.jpg`
**Expected:** Foto muncul

---

## Implementation Checklist

- [ ] Buat file `src/utils/fileHelper.js`
- [ ] Import helper di `surveyController.js`
- [ ] Update `getSurveys()` - list endpoint
- [ ] Update `getSurveyById()` - detail endpoint
- [ ] Update `createSurvey()` - create response
- [ ] Update `updateSurvey()` - update response
- [ ] Verify static file serving di `app.js`
- [ ] Test GET /api/survey
- [ ] Test GET /api/survey/:id
- [ ] Test file accessibility
- [ ] Restart server
- [ ] Confirm dengan frontend

---

## Priority

🔴 **HIGH** - Foto & dokumen tidak bisa di-load di mobile app sekarang!

---

## Notes

- File tetap disimpan dengan path asli di database
- Hanya response API yang di-clean
- Tidak perlu migrate database
- Backward compatible dengan data existing

---

## Contact

Jika ada pertanyaan, hubungi frontend developer atau lihat file Flutter:
`lib/utils/file_helper.dart`
