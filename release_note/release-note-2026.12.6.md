# 🚀 Pholio 2026.12.6

_2026-12-09 · 44 changes since v2026.12.5_

## ✨ Features

### 🏷️ duplicates

- discard exact copies by the user's rules and merge onto the photo kept

### 🏷️ gallery

- take the rating off when its key is pressed on photos that have it
- rate from the keyboard and make rating and keywords of a selection free

### 🏷️ people

- group the faces again once when a library opens with this version
- animate the faces closing the gap after a change on a person's page
- confirm, refuse or move a suggested face from its tile, confirm all at once
- add a hidden switch keeping the people out of the photos
- name faces by the vote of the closest confirmed faces, group the rest at once
- add a global face grouping with constraints, measured on the bench

### 🏷️ slideshow

- tell when the sound of a Windows computer is muted or at 0

## 🐛 Bug fixes

### 🏷️ cli

- print only the command's output and errors on the terminal

### 🏷️ config

- turn the developer tools off in a packaged build

### 🏷️ gallery

- keep a photo's card when its record is replaced
- show a rating by key at once and keep the thumbnail when the file is rehashed
- keep the info panel on the photo shown when a rating by key moves on

### 🏷️ health

- let a stopped content pass leave a stuck read behind

### 🏷️ imports

- choose the phone provider of this computer at run time

### 🏷️ library

- read a file's metadata before replacing its row
- never save a whole media_file row from a background pass

### 🏷️ mcp

- leave the sensitive documents out of the library's counts

### 🏷️ media

- show HEIC photos without a profile as bright on Windows as elsewhere

### 🏷️ metadata

- write to a sidecar whatever a file that cannot be rewritten is changed in

### 🏷️ people

- slide a face coming from another row instead of blinking it
- cover a person's page while a change of faces runs, never grey it
- let a suggested face's buttons take the mouse press

### 🏷️ task

- move long file work off the database pool

## ⚡ Performance

### 🏷️ cli

- build the command line's context from its own Spring AOT pass
- answer the help, the version and argument errors without Spring

### 🏷️ startup

- build the Spring AOT code in every build and use it from the jar

### 🏷️ ui

- add a flush's files to the library's list in one change

## ♻️ Refactoring

### 🏷️ devices

- make the clock assistant's two remaining choices toggle switches

### 🏷️ domain

- break the cycles between the domain's packages

### 🏷️ ui

- replace the radio buttons of the tag name and clock sync views with switches

## 📝 Documentation

### 🏷️ licensing

- write where batch editing stops being free

### 🏷️ whatsnew

- write the note of 2026.12.6

### 🏷️ general

- shrink AGENTS.md to its cross-cutting rules and move the subsystems to doc/

## 💄 Style

### 🏷️ people

- lighten and shrink a suggested face's buttons, enlarge the faces' tiles

## ✅ Tests

### 🏷️ arch

- make more of AGENTS.md's rules executable

### 🏷️ library

- connect the backup test to its own H2 server only

### 🏷️ people

- index each face of the contact sheets by region and file
- draw contact sheets of the faces a vote would name
- add a face grouping bench on a library copy

## 🔧 Chores

### 🏷️ settings

- remove the content hash repair

### 🏷️ general

- remove dead code
