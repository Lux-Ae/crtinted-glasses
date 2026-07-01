# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
Versioning MAJOR.MINOR.PATCH
[CRTinted Glasses Project page](https://luxae.itch.io/lux-crtinted-glasses).


## [Unreleased]

- Select and configure screen_shaders / layers.
- Configure additional shader stack parameters and order.
- App presets.
- Apply and remember presets on startup.
- Custom User Folders.
- Expand LUT importer from png files (currently only 8x8 tiles autoimport).
- Navigation bar visible only when viewing more than 1 image.
- More settings in their respective settings window section.
- Palette importer for shaders that require one.

## 1.6.0 - 2026-06-30

### Added

- Save and Load shader presets.
- Hotkey Remapping in the Settings menu.
- Buttons for viewing Next,Previous and Random Shader selection.
- Buttons for viewing Next,Previous and Random ColorCorrection selection.
- One button access to OBS Virtual Camera for easier mirroring.
- Navigation bar for images.
- Faster Gallery image loading and navigation.
- Shader Gallery preview and selection for current image.
- Color Adjustments (LUT and Gradients) preview gallery.
- Bezel live preview gallery from user folder.
- Screen Reflections live preview gallery from user folder.
- Gallery view can be docked to show a single row or fullscreen.
- Settings window for more complex options that the side panel can't fit.
- Default Theme alternative with thick bars instead of sliders.
- New Themes, items are less cramped and more clearly separated.
- Search box when selecting Shaders (exact search terms) and Color Correction (fuzzy search).
- Screen reflection overlay from any custom image (separate from Bezel Reflections area), so you can edit any image you fancy and keep bezel+screen reflections.
- Show this CHANGELOG in the Help menu tabs.
- Parallax shows warning when not enough images are loaded to show parallax layers (default 8).
- Retro CRT Style Notifications on screen.
- Notifications and Switch status can be disabled, but changes do not persist yet.
- PostProcessing option to affect only Images(Default) -> plus Bezels and Ghosting.
- More built in shaders.

### Changed

- Bloom rendering changes due to Godot Engine version updated to version 4.6.
- Notification popups always show what is activated, even when interface is hidden.
- Default Fit Image setting to Fit Height (previously Fit Width).
- Fit Image NONE setting renamed to Fit Image KEEP_ZOOM.
- Default Saturation to 1.0 in Color Adjustments (previously 1.15).
- Assorted Themes/UI changes like font color, spacing, separators and ordering.
- DietTiramisu theme looks better than ever.
- Some Hokeys not responding as expected.
- HDR support from GodotEngine v4.7 implementation, mostly concerning to Bloom and ToneMapers.
- Help menu font color is more visible, higher contrast.
- Removed duplicate hotkeys for some Effects (Ghosting Key Y / Dot Matrix Key D), most effects are mapped to Keys 1 - 9, but now all hotkeys can be remapped.

### Fixed

- Drag and drop a single image folder should now open correctly, drag multiple folders currently not supported.
- Stretching now affects both sides equally, previously pivot was to top left corner.
- Gallery View crashed when navigating a second image folder.
- Spinbox input keeping focus after entering a value making harder to use all other shortcuts.
- Hiding/showing settings panel while using Diettiramisu theme resized incorrectly after showing.
- Shader parameters should start with their default values in sliders, previously it showed 0 or disabled for all.

### Known Issues
- Shader values with the pixel suffix sometimes fail to update, try entering values in both boxes.
- OBS Virtual Camera shortcut is not mapped, only the OBS switch enables the feature.
- Pixel Downscale Toggle shortcut is not mapped since feature its a work in progress.
- Most Settings don't persist between runs.

## 1.5.1 - 2026-03-02

### Fixed
- Transparent background being blocked by a black square from unused feature.

### Known Issues
- Transparent background shows black canvas when combined with new Shader Layers.

## 1.5.0 - 2026-03-02

### Added

- Some shaders (screen_shaders from now on) can be applied on top of another as layers, each additional shader impacts performance.
- Hotkeys Numerical pad 1 - 9 to toggle additional shader layers (Currently 9 placeholder shaders order and parameters can't be modified yet).
- Hotkey Numerical Pad 0 to disable all additional shader layers.
- Hotkey 9 to toggle Bezel image overlay.
- Include override.cfg template file in the same folder as the executable.
- Transparent window background can be enabled with override.cfg file editing the line display/window/per_pixel_transparency/allowed = true , requires restarting the app to be applied.
- Transparent window background toggle button inside the app, can change the look of some effects mainly brightness.
- Image transparency slider.
- Screenshot button, althought it captures the UI too, press F12 to take screenshots when UI is hidden.
- Hide/Show UI button in the top left corner, autohides after a few seconds but it's always available even when invisible.
- Rendering backend can be changed with override.cfg file "forward_plus", "mobile" to use vulkan, "compatibility" uses opengl but some effects may look different.
- Zoom slider when hovering over zoom value in the corner.
- Bezel image can be a custom image but reflections are limited to the default shape and width for now.
- Bezel image reflections.
- More shaders.
- More types of shader parameters can be adjusted, and more robust for external shaders.
- Image Fit (Width/Height/Full Size) setting now persists/resizes images when navigating.
- Add Image Fit toggle, NONE to keep current zoom level between images.
- Image Fit setting now persists/resizes images when navigating.
- Internal FPS limit, low values impact the whole app responsiveness to actions.
- Vsync toggle.
- HDR toggle.
- Ability to change "crtinted_glasses" prefix in screenshots to a custom prefix, but date is appended before it.
- Display Framerate in window title.
- Preview Color correction when its a built-in gradient, LUT files won't show.
- Help menu button.
- Some settings marked with * have additional info when mouse hovers over.

### Changed

- Image source sections now positioned at the top (Opening Image, Desktop Mirroring and Clipboard Monitoring).
- Desktop Mirroring monitor selection is now a button, spinbox had focus issues capturing all hotkeys.
- Internal Rendering backend from Mobile to Forward+.
- Stretching sliders allow smaller increments.
- Disable Godot physics and audio backends for performance.
- Bloom defaults tweaked to be more subtle, increased slider max value to compensate.
- CRTNessie_VHS shader smear default lowered.
- Image was slightly stretched in all previous versions when shader was active, now it has it original aspect ration when possible.

### Fixed

- Mention command line options to offload the shader processing to another available GPU/iGPU, available in previous versions.
- Desktop Mirroring scale now allows to input a value when double clicked like every other slider.
- Scrolling with mouse no longer modifies or resets sliders it hovers over.
- Removed duplicate sliders for shader parameters.

### Known issues
- Hiding/showing settings panel while using Diettiramisu theme may resize incorrectly after showing, functionality unaffected.
- Transparent window background screenshots don't capture the bloom effect in the transparent parts of the image, this is expected due to how filters work.
- Dropdown menus are affected by Bloom and Color Correction making them unreadable at high values.

## 1.4 - 2026-01-08	

### Added 
 
- Virtual Camera feed support to work in tandem with OBS Studio Virtual Camera (Linux, MacOS).
- Mouse pass-through can be toggled so clicks can bypass the shader window if its on top of the desired window/area, to go with the virtual camera when in full screen.
- Always on top window toggle.
- Windows and MacOS  "glass mode" first implementation, basically the window now ignores itself from capture so it can be used full screen over everything else, but also becomes impossible to capture or screenshot externally, F12 screenshots should work, unfortunately not available for Linux, and no hovering over the window like a magnifier glass.
- More Window resizing options accessible with mouse, no longer keyboard only.
- Zoom controls when hovering over the zoom percentage.

### Fixed

- Settings panel now resizes along window size allowing scrolling at smaller sizes, previously it was stuck at default size.
- Dragging an image while desktop mirroring is active disables mirroing.
- Minor UI fixes.
- Thumbnail mode (pressing M) navigation now correctly changes to the clicked image when viewing images.

### Changed

- Improved contrast for buttons in the default theme.
- Bloom defaults to be less drastic.
- Stretch sliders allow smaller increments.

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
