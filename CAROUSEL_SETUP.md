# Dynamic Image Carousel Setup Guide

This guide explains how to set up and configure the dynamic image carousel feature in The Rock Radio app.

## Overview

The app now includes a dynamic image carousel in the reserved space at the bottom of the home screen. This carousel can be updated remotely without requiring an app update by using Google Sheets and Google Drive.

## Setup Instructions

### 1. Create a Google Sheet

1. Go to [Google Sheets](https://sheets.google.com) and create a new spreadsheet
2. Set up the following columns in the first row (the exact column names are required):
   - **imageUrl** - URL to the image (can be Google Drive or any public image URL)
   - **title** - Title text to display on the carousel item
   - **description** - Description text to display on the carousel item
   - **linkUrl** - (Optional) URL to open when the carousel item is tapped

   **Important:** The column headers must be exactly as shown above, including case sensitivity.

3. Add your carousel items in the rows below, one item per row

### 2. Publish the Google Sheet to the Web

1. In Google Sheets, go to **File > Share > Publish to the web**
2. Select "Entire Document" and choose CSV format
3. Click "Publish" and copy the provided URL
4. The URL should look like: `https://docs.google.com/spreadsheets/d/e/2PACX-xxxx/pub?output=csv`

**Note:** If you don't publish the sheet, the app will automatically try to convert the edit URL to an export URL, but publishing is recommended for reliability.

### 3. Configure the App

1. Open the file `lib/services/carousel_service.dart`
2. Update the `_sheetUrl` variable with your published Google Sheet URL:

```dart
final String _sheetUrl = 'YOUR_PUBLISHED_SHEET_URL_HERE';
```

3. (Optional) If you want to use a specific sheet within your Google Sheet document, you have two options:

   a. Include the sheet GID directly in the URL:
   ```
   https://docs.google.com/spreadsheets/d/YOUR_SHEET_ID/edit?usp=sharing&gid=123456789
   ```
   
   b. Or update the `_sheetName` variable in the code:
   ```dart
   final String _sheetName = 'YOUR_SHEET_NAME';
   ```

**Finding a Sheet's GID:** 
- Open your Google Sheet in a browser
- Click on the sheet tab you want to use at the bottom of the screen
- Look at the URL in your browser - it will change to include `gid=XXXXXXX` at the end
- The number after `gid=` is your sheet's unique identifier

**Using Multiple Sheets:** You can create different sections in your app that each use a different sheet from the same Google Sheet document by:
1. Creating multiple sheet tabs in your Google Sheet (e.g., "Carousel1", "Carousel2")
2. Finding the GID for each sheet as described above
3. Creating separate services or modifying the existing one to support multiple sheet URLs

### 4. Host Images on Google Drive

For images hosted on Google Drive:

1. Upload your images to Google Drive
2. Right-click on an image and select "Share"
3. Make sure the image is set to "Anyone with the link can view"
4. Copy the sharing link
5. Convert the sharing link to a direct image link by replacing:
   - `https://drive.google.com/file/d/YOUR_FILE_ID/view?usp=sharing`
   
   with:
   
   - `https://drive.google.com/uc?export=view&id=YOUR_FILE_ID`

6. Use this direct link in your Google Sheet's imageUrl column

## Carousel Item Format

Each carousel item in your Google Sheet should have the following information:

| imageUrl | title | description | linkUrl (optional) |
|----------|-------|-------------|-------------------|
| https://example.com/image1.jpg | Title 1 | Description text 1 | https://example.com |
| https://drive.google.com/uc?export=view&id=YOUR_FILE_ID | Title 2 | Description text 2 | |

## Troubleshooting

- If the carousel doesn't load, check that your Google Sheet is properly published and accessible
- For image loading issues, verify that image URLs are publicly accessible
- The app includes fallback images if remote content cannot be loaded

## Advanced Configuration

### Carousel Options

You can modify the carousel behavior by editing the `CarouselOptions` in `lib/screens/home_page.dart`:

```dart
options: CarouselOptions(
  height: double.infinity,
  viewportFraction: 0.8,  // Controls how much of adjacent slides is visible
  enlargeCenterPage: true,  // Makes the center slide larger
  autoPlay: true,  // Auto-advances the carousel
  autoPlayInterval: const Duration(seconds: 5),  // Time between slides
  autoPlayAnimationDuration: const Duration(milliseconds: 800),  // Animation speed
  autoPlayCurve: Curves.fastOutSlowIn,  // Animation curve
  enableInfiniteScroll: true,  // Allows infinite looping
),
```

**Note:** We're using the `flutter_carousel_widget` package for the carousel implementation.

### Implementing Multiple Carousels

To implement multiple carousels in different parts of your app, each using a different sheet from the same Google Sheet document:

1. Create a factory method or extend the CarouselService class:

```dart
// Example of a factory method approach
class CarouselService extends ChangeNotifier {
  // ... existing code ...
  
  // Factory method to create a service for a specific section
  static CarouselService forSection(String sectionName, String gid) {
    final service = CarouselService();
    // Update the URL to include the specific sheet GID
    service._sheetUrl = 'https://docs.google.com/spreadsheets/d/YOUR_SHEET_ID/edit?usp=sharing&gid=$gid';
    return service;
  }
}

// Usage example:
// In your provider setup
final homeCarouselService = CarouselService.forSection('home', '0'); // First sheet
final eventsCarouselService = CarouselService.forSection('events', '123456789'); // Events sheet
```

2. Use the appropriate service instance in each widget that needs a carousel:

```dart
// In your home page
final carouselItems = Provider.of<CarouselService>(context).items;

// In your events page
final eventsCarouselItems = Provider.of<EventsCarouselService>(context).items;
```

Adjust these values and approaches to customize the carousel appearance and behavior for each section of your app.