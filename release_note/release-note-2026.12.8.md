# 🚀 Pholio 2026.12.8

_2026-12-12 · 43 changes since v2026.12.7_

## ✨ Features

### 🏷️ health

- open the person of a +px line on the review of their faces

### 🏷️ imports

- merge the new folder's first level with a destination of the same name

### 🏷️ memories

- play a memory's slideshow in its kind's own order
- add a birth memory and say ages from the birth date
- start the photo frame when the whole computer is idle
- add surprise me and a photo frame on idle
- show the memory of the day over the gallery and on the sidebar
- add less expected memories, a moment row and sections
- bring back memories by themselves, a card each

### 🏷️ metadata

- close an ExifTool process left unused for ten minutes
- put ExifTool first in the format factories, HEIC, AVIF, WebP and DNG into the file
- write a patch into a file through ExifTool, under today's rules
- keep ExifTool processes open behind a switch, and let the user name their own
- find the ExifTool the installers carry, and tell when it is missing

### 🏷️ people

- a new try of a failed write of the people is an operation of its own, one per operation it failed in
- keep adding faces on after one named, Escape gives up the face under way
- show a nickname in Pholio while the files keep the main name
- guess a birthday from the day met in the most years, others' birthdays left out
- use a person's birth and death: age on the photo, birthdays, recognition
- give a person other names, a birth and a death, and guess their birthday

### 🏷️ settings

- align every setting flush right, labels over the width left, a background per group

### 🏷️ slideshow

- say the end over the last photo of a slideshow not in a loop

## 🐛 Bug fixes

### 🏷️ burst

- group a burst a few seconds after its last photo is analysed

### 🏷️ gallery

- show the bars again when the photo open is marked to delete, its button red
- skip cells still laid out for a replaced list when finding the rows on screen

### 🏷️ library

- read the hashes of a library not served as it is, never migrated
- cut a file's modification time to the microsecond instead of letting H2 round it

### 🏷️ media

- size a HEIF by its primary image, an iPhone's edited version upright

### 🏷️ memories

- tie the photo frame on the computer to the photo frame

### 🏷️ metadata

- read a list ExifTool returns before writing, several IPTC keywords no longer refuse the write
- let ExifTool write a file with a flaw it calls minor

### 🏷️ notifications

- save a notification naming no target as a plain one

### 🏷️ people

- try a failing write of the people again at the next starts, given up after 3
- work the memories out again when a person's card changes, and star the name shown in the accent colour
- keep the faces to confirm on top of a person's page, whichever the order

### 🏷️ redeye

- keep circling an eye on after one, until Escape or E

### 🏷️ share

- ask a LocalSend offer again when its handshake is cut, and keep the tests off the multicast group
- refuse a LocalSend file announced with no size and stop at the size announced

## ⚡ Performance

### 🏷️ imports

- load the device import's classes ahead when a device is plugged in

## ♻️ Refactoring

### 🏷️ ui

- give dialogs' wrapped texts ControlFactory.paragraph

## 📝 Documentation

### 🏷️ whatsnew

- add the notes of 2026.12.8

## ✅ Tests

### 🏷️ people

- measure which vote could confirm a face without asking

### 🏷️ share

- retry a LocalSend sending that fails on a slow TLS handshake
