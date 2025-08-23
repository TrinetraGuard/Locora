// Google Apps Script for Location Tracking
// Add this complete code to your Google Apps Script project

function doGet(e) {
  // Handle GET requests (when someone visits the Web App URL)
  return ContentService
    .createTextOutput(JSON.stringify({ 
      status: "success", 
      message: "Location tracking service is running",
      timestamp: new Date().toISOString()
    }))
    .setMimeType(ContentService.MimeType.JSON);
}

function doPost(e) {
  try {
    if (!e.postData || !e.postData.contents) {
      throw new Error("No POST data received");
    }

    var data = JSON.parse(e.postData.contents);

    var uid = data.uid || "";
    var name = data.name || "";
    var latitude = data.latitude || "";
    var longitude = data.longitude || "";
    var timestamp = new Date(); // server-side timestamp

    var sheet = SpreadsheetApp.getActiveSpreadsheet().getSheetByName("UserLocations");

    if (!sheet) {
      throw new Error("Sheet 'UserLocations' not found");
    }

    // get UID column (A), skip header row
    var uidColumn = sheet.getRange(2, 1, Math.max(sheet.getLastRow() - 1, 1), 1).getValues();
    var foundRow = -1;

    for (var i = 0; i < uidColumn.length; i++) {
      if (uidColumn[i][0] === uid) {
        foundRow = i + 2; // +2 (header + 1-based index)
        break;
      }
    }

    if (foundRow !== -1) {
      // Update existing row
      sheet.getRange(foundRow, 2).setValue(name);
      sheet.getRange(foundRow, 3).setValue(latitude);
      sheet.getRange(foundRow, 4).setValue(longitude);
      sheet.getRange(foundRow, 5).setValue(timestamp);
    } else {
      // Add new row
      sheet.appendRow([uid, name, latitude, longitude, timestamp]);
    }

    return ContentService
      .createTextOutput(JSON.stringify({ status: "success", uid: uid }))
      .setMimeType(ContentService.MimeType.JSON);

  } catch (error) {
    return ContentService
      .createTextOutput(JSON.stringify({ status: "error", message: error.message }))
      .setMimeType(ContentService.MimeType.JSON);
  }
}
