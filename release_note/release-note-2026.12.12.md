# 🚀 Pholio 2026.12.12

_2026-12-28 · 75 changes since v2026.12.11_

## ✨ Features

### 🏷️ assistant

- set up the chat with a wizard in its panel

### 🏷️ backup

- turn the daily copies on in the backups screen, its sections with an icon
- turn the backup copy on per library, the screen in two sections
- warn when the backup copy is on the photos' disk
- import to the backup copy too, Pro to try
- trash, verify and restore the photos of the backup copy
- copy the photos to the backup on the other disk
- show what closing waits for, with a skip for the copy to the other disk
- bound the copy on closing, send the preferences and watermarks too
- copy on closing, restore a library from the other disk, warn when late
- send the libraries' backups to another disk

### 🏷️ cast

- play videos and Live Photos on a television

### 🏷️ devices

- place a photo taken during a pause between its neighbours
- replace a camera's frozen place by its neighbours'
- fix the time, time zone and place of a selection in one action

### 🏷️ export

- group the exports in one menu and offer to open Photos after a send
- send photos to Apple Photos from the Export screen
- send photos to Apple Photos from the command line

### 🏷️ health

- find the files whose extension lies about their content and rename them
- find the empty folders left in the library and delete them

### 🏷️ imports

- let an import choose the folder of its backup copy
- let the wizard go on while the sources are read, their progress shown
- ask the import's questions one at a time in a wizard
- sort new subfolders by year, month then day by default

### 🏷️ instance

- open the library holding a path opened from the file manager
- open a folder from the services menu on macos
- open a folder or a photo from the file manager

### 🏷️ library

- say in the views when an analysis is turned off
- choose per library which analyses run on the photos
- show the wizard's answers as rows in the theme's colours
- cancel the wizard of a library just made, back to the one before
- add a step-by-step wizard to set up a new library

### 🏷️ licensing

- count every Pro feature's use where it is applied
- show Pro subscribers what Pro served them

### 🏷️ preview

- say how far a place moves and why each value changes

### 🏷️ settings

- show the thumbnails under the gallery's entry
- give each action row its kind and open sub-pages in place of dialogs

### 🏷️ slideshow

- title card written by the chat's agent and shown on the television
- show the date and place of the photo on the cast remote control

### 🏷️ ui

- glide a wizard's card from one step's height to the next's
- share the wizard's card, parts and the switch to the full view

## 🐛 Bug fixes

### 🏷️ assistant

- count no Pro use for the wizard's test question
- show the wizard while no agent is chosen, the one installed preselected
- keep Pholio's tools when the wizard's pick restarts the agent
- open the conversation when the agent proposed is installed

### 🏷️ backup

- keep the backups' lists visible, the folder before its button, the page fitted to its width
- show the closing copy's panel as a card
- ask which library to restore from the other disk under the table

### 🏷️ devices

- correct a camera's time zone its place contradicts
- keep the day lines in place in the time and place dialog

### 🏷️ export

- name Apple Photos, not Immich, in the texts of a send to Photos

### 🏷️ gallery

- read the information panel's database rows off the FX thread
- show an offline photo's thumbnail with a badge, not a box over it

### 🏷️ imports

- let the import wizard stop the import running
- count the wizard's figures once per pulse, not per photo checked
- skip a file a phone refuses instead of stopping the whole copy
- keep the sidecar of a duplicate the library does not have

### 🏷️ instance

- keep the path pholio is launched for, photos and videos in the services menu

### 🏷️ library

- no endless measuring for an empty folder, short times in the model tiles

### 🏷️ mcp

- count the quality flaws a search finds

### 🏷️ metadata

- write the offset of a corrected date into the file
- force a rewritten file to the disk before it replaces the original
- keep both of two edits of the same photo made at once

### 🏷️ preview

- give a version or a Live Photo video its photo's reason

### 🏷️ reorganize

- never replace a file that appeared at the target during a move

### 🏷️ ui

- let photo menus act on the selection in more views
- keep the health check within the window, name the undo confirmation

## ⚡ Performance

### 🏷️ imports

- read the IPTC templates once per plan, not once per photo

## ♻️ Refactoring

### 🏷️ licensing

- count an evaluation's Pro use in ProUsage

### 🏷️ ui

- share the place dialog of the messaging and the time and place tools

## 📝 Documentation

### 🏷️ licensing

- require a Pro usage counter for every Pro action

### 🏷️ whatsnew

- write the notes of 2026.12.12

## 💄 Style

### 🏷️ library

- drop the wizard's unused step count

## ✅ Tests

### 🏷️ devices

- measure the time and place plan on 20 000 photos of 100 000

### 🏷️ recognition

- read each queue line's job on the thread writing it
