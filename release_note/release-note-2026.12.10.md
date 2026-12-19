# 🚀 Pholio 2026.12.10

_2026-12-19 · 51 changes since v2026.12.9_

## ✨ Features

### 🏷️ export

- propose at startup to resume a send to Immich
- send photos to Immich with a free quota

### 🏷️ feedback

- polls in the suggestions dialog, a dot on the bulb for a new one
- one suggestions dialog with tabs, taking back a suggestion and the team's word
- vote for the most requested ideas
- open « Propose an idea » from the status bar
- propose an idea or report a problem from Pholio

### 🏷️ gallery

- open a photo with Space in every photo grid

### 🏷️ gitea

- keep the from-user marking and request count in the sync

### 🏷️ health

- report photos given one hour and restore their times from the camera clock

### 🏷️ imports

- keep the edits of Apple Photos (.AAE) beside their photo

### 🏷️ library

- keep a portable library's photos in its folder, open it from a command
- make an existing library portable
- keep a portable library's thumbnails and pause it when its disk goes
- create and open a portable library beside its photos

### 🏷️ slideshow

- show polaroids on paper in the mosaic by default
- show the mosaic on paper, its photos as polaroids
- name five people at most in a mosaic's caption
- name the people and give the photos more room in the mosaic
- set two or three landscapes together in the mosaic
- play a memory in mosaic and describe the mosaic in the guide
- cast the mosaic's screens to a television
- write the mosaic's screens into the slideshow video
- show the mosaic's screens in the slideshow window
- set a portrait beside its only landscape companion
- plan the mosaic's screens from photos that go together
- show at most so many photos and videos, the best first

## 🐛 Bug fixes

### 🏷️ ci

- run a failing test once more on the NAS, loosen a video timing
- give Maven the runner's /m2 cache, mount /tmp on the NAS's disk

### 🏷️ library

- never report a change of a library just closed
- widen the new library and make portable dialogs

### 🏷️ recognition

- start ONNX Runtime under the C numeric locale on Linux

### 🏷️ share

- keep a LocalSend device lost off the list, restart a dead helper

### 🏷️ slideshow

- cover the whole screen with paper and draw a background per screen
- declare the slideshow.limit preference

### 🏷️ ui

- widen a dialog cutting a text on X11, fit the watermark column

### 🏷️ general

- keep a nullable Long boxed in four conditional expressions

## 📝 Documentation

### 🏷️ privacy

- say an AI model sorts the ideas sent, its text redacted

### 🏷️ whatsnew

- write the 2026.12.10 note

## ✅ Tests

### 🏷️ library

- serve the test's own thumbnail cache before writing one

### 🏷️ map

- run the basemap's drawing time with the perf tests

### 🏷️ ui

- wait for the sidebar and the search field instead of sleeping

### 🏷️ general

- make the tests pass on Linux and on a loaded machine

## 🔧 Chores

### 🏷️ ci

- run verify at each push on main on the NAS's Gitea runner

### 🏷️ deps

- upgrade AtlantaFX to 3.0.0 and GemsFX to 4.21.0
- upgrade ACP and its adapters, sqlite-jdbc, Jollyday, commons-codec, ArchUnit
- upgrade TwelveMonkeys, metadata-extractor and imageio-native
- upgrade ONNX Runtime to 1.32.0
- upgrade Error Prone, NullAway, MapStruct and the Maven plugins
- upgrade Spring Boot to 4.2.1 and Spring AI to 2.1.1
- align JavaFX with the Zulu FX 27.0.1 JDK
