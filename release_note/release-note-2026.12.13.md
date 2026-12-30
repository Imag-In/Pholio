# 🚀 Pholio 2026.12.13

_2026-12-29 · 47 changes since v2026.12.12_

## ✨ Features

### 🏷️ collage

- make a collage from a selection of photos

### 🏷️ documents

- show the documents in the gallery from the preferences
- keep screenshots and documents out of the gallery

### 🏷️ export

- export a selection as a static web gallery

### 🏷️ gallery

- open the card's context menu on the photo open

### 🏷️ licensing

- give an ambassador's referral code, show the ambassador their referrals
- invite the free edition to become an ambassador during a campaign
- mark what the free edition creates with « Made with Pholio »
- show Pro's use as figures and highlight the features used
- send the licence key to another Pholio with LocalSend
- keep the licence dialog's buttons in a bar that never scrolls
- confirm before an ambassador turns the statistics off

### 🏷️ mcp

- give the assistants the text read in a photo

### 🏷️ metadata

- write through ExifTool by default

### 🏷️ ocr

- read the text of a photo from the information panel
- read the text of the documents in the background and search it with text:
- read the text of a photo with PaddleOCR's models

### 🏷️ poster

- print a photo or a collage as a poster on several sheets

### 🏷️ sensitive

- let the user say a photo is sensitive or not

### 🏷️ settings

- pick the ExifTool path with an open button, clear it with reset

### 🏷️ slideshow

- add a guided wizard and a tabbed full view over one bar

### 🏷️ telemetry

- send what each Pro feature served, as ranges

### 🏷️ ui

- end Pholio when the context never finishes closing
- hide the main window at once and show a closing screen
- keep every dialog's buttons in a bar that never scrolls

## 🐛 Bug fixes

### 🏷️ cast

- smooth the clips' transitions on a television

### 🏷️ cli

- open the window on the library --library names

### 🏷️ compare

- send the photos checked with Cmd/Ctrl+D

### 🏷️ export

- keep the web gallery's problems on one line

### 🏷️ gallery

- drop the thumbnail decodes no card waits for any more
- put a thumbnail asked again back at the head of the queue
- show the thumbnails on screen before the ones scrolled past
- afficher la vignette du disque d'une photo hors ligne

### 🏷️ library

- leave a folder alone when its listing names an entry twice

### 🏷️ logs

- write the log file from a run in the IDE too

### 🏷️ sidebar

- space the entry after a closed Albums as two leaves

### 🏷️ ui

- never remember a dialog's size widened for a cut text
- cap every dialog at 90 % of the window's height, scrolling beyond

## ⚡ Performance

### 🏷️ library

- créer une nouvelle bibliothèque par la baseline Flyway 2027

## 📝 Documentation

### 🏷️ tasks

- describe how the thumbnails on screen go first

### 🏷️ whatsnew

- write the notes of 2026.12.13

## 💄 Style

### 🏷️ compare

- show the header's measures in the normal text size

## ✅ Tests

### 🏷️ documents

- an import shows the documents it brought
- measure the documents left out of the gallery on 100 000 files

### 🏷️ ocr

- decode the bench's photos as the text recognition service does

### 🏷️ ui

- fail a test whose dialog still cuts a text

## 📦 Build

### 🏷️ conf

- post merge fix
