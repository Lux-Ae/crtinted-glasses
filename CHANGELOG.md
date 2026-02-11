# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
Versioning MAJOR.MINOR.PATCH
[Project page](https://luxae.itch.io/lux-crtinted-glasses).


## [Unreleased]

### Added

- Some Shaders can be layered on top of another layer.
- FPS Target in Ghosting section, note that it affects the whole app input responsiveness as well at lower FPS.
- Include settings override.cfg template file in the same folder as the executable.
- More shaders.
- More types of shader parameters can be adjusted.

### Changed

- Desktop Mirroring monitor selection is now an option button, spinbox had focus issues.
- Internal Rendering backend from Mobile to Forward+.
- Stretching sliders allow smaller increments.
- Disable Godot physics and audio backends 

### Fixed

- Mention command line options to offload the shader processing to another available GPU/iGPU, available in previous versions.
- Desktop Mirroring scale now allows to input a value when double clicked like every other slider.
- Removed duplicate sliders for shader params

## 1.4 - 2026-01-08


### Added 
 
- Virtual Camera feed support to work in tandem with OBS Studio (Linux, MacOS).
- Mouse pass-through can be toggled so clicks can bypass the shader window if its on top of the desired window/area, to go with the virtual camera when in full screen.
- Always on top window toggle.
- Windows and MacOS  "glass mode" first implementation, basically the window now ignores itself from capture so it can be used full screen over everything else, but also becomes impossible to capture or screenshot externally, F12 screenshots should work, unfortunately not available for Linux, and no hovering over the window like a magnifier glass.
- More Window resizing options accessible with mouse, no longer keyboard only.

### Fixed

- Improved contrast for buttons in the default theme.
- Settings panel now resizes along window size allowing scrolling at smaller sizes, previously it was stuck at default size.
- Dragging an image while desktop mirroring is active disables mirroing.
- Minor UI fixes.

## 1.3 - 2026-01-03

### Added

- File monitor, automatically reloads a file after a set time, in case you are saving a drawing and viewing it with CRTinted Glasses.
- Clipboard monitor, automatically tries to show clipboard images inside the app, like a selection copied in Krita and even some file explorers when you copy one image.
- Custom shaders can have their parameters adjusted, mostly.
- Test Shaders, Rainbow, VHS, CRT.
- Double clicking a slider allows to you type an exact value.
- Clicking Zoom indicator now resets zoom.
- More parameters that can be adjusted, Exposure in particular for limiting or enhancing bloom and overblown lighting, still requires either bloom or color adjustment enabled.
- Mac version can stay if it works, but no way to test, support will be hit or miss.

### Fixed
- Scroll wheel can now scroll down the settings panel, just watch out to not scroll over a slider, but dragging text areas up and down is my preferred way of navigating.

## 1.1.98 - 2025-12-23

### Added

- Desktop Mirroring.
- Minimap view.

### Fixed

- All 3 themes can be selected, previously only showed an empty list.
- All 3 color correction gradients can be selected, previously only showed an empty list.
- Minor UI fixes

## 1.0.98 - 2025-12-22

### Added

- Parallax Layers first implementation when more than one image is open.
- Ghosting effect overlay, residual images trying to mimic GB afterimage refresh.
- Color Correction Presets, before there was only Warm colors.
- Open files and folders from file explorer.
- Command line functionality to open files and folders (Linux only).
- Theme Diet Tiramisu.
- Theme selection setting is now saved.
- More adjustable settings.


### Fixed

- Selecting default shader button now works, previously it didn't reload the default shade.
- Reworked keyboard shortcuts to mimic other programs like pqiv more closely.

## 1.0.0 - 2025-12-09

### Added

- Initial Release.

### Changed
### Deprecated
### Removed
### Fixed
