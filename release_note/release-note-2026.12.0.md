# 🚀 Pholio 2026.12.0

_2026-12-03 · 82 changes since v2026.11.13_

## ✨ Features

### 🏷️ assistant

- show the AI as sparkles instead of a robot

### 🏷️ cast

- show and set the television's own volume
- play the slideshow's music on the television
- turn the slideshow on a television on
- show the caption, the names and Ken Burns on the television
- launch Pholio's own receiver, fading between photos
- drive a television's Cast receiver behind pholio.cast.enabled

### 🏷️ compare

- say when no photo is clearly better and mark the suggested frame
- compare 2 to 9 photos in a grid
- ask the chat's agent for a second opinion on a pair

### 🏷️ crop

- crop the map, trash, clean-up and album thumbnails, refuse a developed JPEG

### 🏷️ duplicates

- look a folder outside the library up in it

### 🏷️ gallery

- crop the photo open, without a dialog
- correct red eyes on the photo open, without a dialog
- group bursts and bracketed series into stacks

### 🏷️ health

- wrap a file's detail over several lines in the health check
- explain date anomalies and date files from their name

### 🏷️ i18n

- let users propose corrections of the translation
- offer Korean and Polish
- offer Italian, Portuguese of Portugal and Brazil, and Traditional Chinese

### 🏷️ import

- receive photos from a phone with LocalSend
- undo an import from the history

### 🏷️ metadata

- show, edit and search a photo's title

### 🏷️ network

- tell two Pholio of the same alias apart
- give each Pholio an alias the network shows

### 🏷️ retouch

- correct red eyes on the photo and find them in the health check
- correct red eyes as a new version in the photo's stack

### 🏷️ share

- share the photo open from its own button
- open Windows' share sheet with the photos
- share photos nearby with LocalSend, AirDrop and the system's menu

### 🏷️ shell

- fold the left sidebar into a rail of icons
- put the focus in the guide's search field as it opens

### 🏷️ site

- add the pricing page

### 🏷️ slideshow

- say when the computer's sound is off on macOS
- show a map marker before the place and last 10 s a photo by default
- cast the slideshow to a television, with a remote control

### 🏷️ stacks

- find the bursts and bracketed series of the library
- open a stack to see, compare and choose its versions

## 🐛 Bug fixes

### 🏷️ cast

- wait up to 30 s for a receiver to start

### 🏷️ compare

- bring the comparison window in front on L and R from another screen

### 🏷️ duplicates

- refuse a folder of the library in the "In a folder" tab

### 🏷️ i18n

- say "the library" where the English left "Photothèque"

### 🏷️ import

- record deleted sources for an import only

### 🏷️ library

- keep a photo trashed while its thumbnail is made in the trash

### 🏷️ media

- convert colours once on macOS and apply a HEIF's profile on Windows
- show and export the colours of photos not in sRGB

### 🏷️ scheduling

- pass over a startup task that fails and stop once the context closes

### 🏷️ shell

- show the guide's results again on going back from one
- keep the guide's search count still while typing
- stop the user guide's search freezing the window

### 🏷️ startup

- have the splash screen's bar move all along

## ⚡ Performance

### 🏷️ library

- read a share's metadata 64 files at once on a folder load
- read each photo once for the metadata catch-ups

### 🏷️ media

- read a JPEG's header in one go and its sidecars from the listing

### 🏷️ startup

- open ONNX Runtime at the first analysis

## ♻️ Refactoring

### 🏷️ server

- share one local server component, its certificate and tokens

## 📝 Documentation

### 🏷️ cast

- note that the NAS serves the receiver page without caching

### 🏷️ site

- say in the privacy policy that a television loads the cast page
- present what 2026.11.13 brings

### 🏷️ whatsnew

- write the 2026.12.0 note

## ✅ Tests

### 🏷️ gallery

- say where a live photo's clip stands when it does not end
- read the cards' highlight on the FX thread in ThumbnailGalleryPaneTest

### 🏷️ help

- run the guide's search timing with the perf tests only

### 🏷️ import

- say why an undone import cannot be undone again

### 🏷️ library

- read the work's end before it leaves the maintenance gate

### 🏷️ recognition

- make the scene queue's run test independent of other queues and timing

### 🏷️ general

- keep the search field and tile tests from flaking

## 🔧 Chores

### 🏷️ i18n

- sync site translations
- mark ko and pl synced
- mark it, pt, pt_BR and zh_TW synced
- mark de, es, ja and zh synced
- sync zh translations
- sync ja translations
- sync es translations
- sync de translations
- mark the site's de, es, ja and zh synced
- sync the site's zh translations
- sync the site's ja translations
- sync the site's es translations
- sync the site's de translations

### 🏷️ licensing

- date PHOTO_STACKS to the next release

### 🏷️ startup

- add a bench timing desktop launches
