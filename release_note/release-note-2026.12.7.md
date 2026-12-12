# 🚀 Pholio 2026.12.7

_2026-12-12 · 67 changes since v2026.12.6_

## ✨ Features

### 🏷️ assistant

- help set up the address search provider from the chat, its key in the secret store

### 🏷️ cleanup,duplicates

- keep the tools' work when they are left

### 🏷️ crop

- write the crop as a new photo in expert mode

### 🏷️ duplicates

- open the automatic discard on ready-made recipes
- flag similar groups forming an HDR series and open them in the HDR tool

### 🏷️ export

- export and share a cropped photo cropped, and find them with is:cropped

### 🏷️ export,geo,tags,hdr,live-videos

- keep the tools' work when they are left

### 🏷️ hdr

- fold the advanced settings and the analysis away in the workbench
- choose what becomes of the frames before merging, batch report
- full-resolution loupe, clipping and motion overlays, histogram
- give the open series more room and hold to see the frame
- review and merge a series in the HDR tool, without a dialog

### 🏷️ health

- correct a sidecar in conflict with its photo

### 🏷️ imports

- start a phone's period six months before its latest photo not imported
- date undated files from their names and check no phone photo by default

### 🏷️ javafx

- keep library-wide work off the JavaFX thread

### 🏷️ library

- stop following a subfolder while keeping it visible

### 🏷️ navigation

- make the tools' tabs screens of the back button

### 🏷️ people

- sort a person's faces by capture date, newest or oldest first
- add a face from a round + after the faces of the info panel
- propose who a face framed by hand is, its name under the frame
- add by hand a face the analysis missed
- list the confirmed faces that cannot all be right
- review only the faces that drew refusals, correct a face from the info panel
- review the confirmed faces that mislead the recognition, in expert mode
- keep a refused face's like away from the vote
- prefer the confirmed faces of the same time in the vote
- ask "same person?" about the groups nobody named
- hide the small unnamed groups behind a link

### 🏷️ preview

- play videos and Live Photos in the photo preview, zoom it, send it to the comparison

### 🏷️ reorganize

- keep the folders checked and the target when the tool is left

### 🏷️ slideshow

- open on a title card, written by the chat's model or by Pholio
- download Pholio's music as soon as it is chosen
- cast the slideshow to a DLNA television
- show a television connected as a screen through AirPlay or Miracast

### 🏷️ tags

- select several tags on the map, show them as one, say why one is left out
- say how to select several tags to merge them

### 🏷️ tools

- thumbnails cache tool, unused thumbnails clean-up and size limit

## 🐛 Bug fixes

### 🏷️ faces

- stop leaving small sharp faces out as blurred, and say what a new detection added

### 🏷️ gallery

- resolve a search's filters off the JavaFX thread
- answer the card menu's stack again entries from memory, off the fx thread

### 🏷️ hdr

- remember the settings as changed, trash the frames by default, settings full height

### 🏷️ imports

- outline the sources with their title, and keep a clicked destination in place
- tell a phone that no longer answers, and stop listing it again

### 🏷️ instances

- bring the other window forward on windows

### 🏷️ naming

- replace gemsfx's history button with a menu of our own

### 🏷️ people

- size the name field under a framed face, Escape cancels the face
- let the doubtful faces' review empty once they are dealt with
- let a person's face put on an animal go back to a person
- show each face of a person on the photo in the info panel
- keep a face refused for an unnamed group out of it

### 🏷️ slideshow

- size the slideshow's dialog by its content every time
- list Pholio's tracks in a popover, not in the label

### 🏷️ ui

- close every window with the main one, and show the slideshow's title card 10 s
- tell a frame slow to draw from work on the fx thread in the stall watch
- keep the tags title and the HDR hints whole in every language

## ⚡ Performance

### 🏷️ startup

- train the JDK AOT cache of a Windows installation at its first start

## ♻️ Refactoring

### 🏷️ gallery

- split GalleryView into capability beans

## 📝 Documentation

### 🏷️ agents

- assign a Gitea issue when starting work on it

### 🏷️ whatsnew

- write the 2026.12.7 note

## 💄 Style

### 🏷️ gallery

- group the open photo's buttons, changes on the left, viewing on the right

### 🏷️ shell

- show the imports with a photo and a plus in the sidebar

## ✅ Tests

### 🏷️ people

- measure the confirmed faces that look like another person
- measure a vote preferring confirmed faces of the same time
- compare SFace with another face model on a library copy
- measure sharpness and head turn of faces on their photos
- measure whether stored face measures tell the wrong votes
