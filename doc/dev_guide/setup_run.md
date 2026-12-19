# How to run API Dash locally?

**Step 1 -** Fork the project.

**Step 2 -** Create a clone of the forked project on your computer to run it locally.

**Step 3 -** Based on your desktop environment, enable Windows, macOS, or Linux for the project. Select the same target device.  
Choose any of the following platforms: `windows`, `macos`, `linux`, `android` or `ios`.

```bash
flutter create --platforms=<platform> .
```

**Step 4 -** Check [Platform Specific Instructions](https://github.com/foss42/apidash/blob/main/doc/dev_guide/platform_specific_instructions.md) to add required platform specific configurations.   

**Step 5 -** Setup melos

As API Dash is a monorepo with multi-package architecture we use [melos](https://pub.dev/packages/melos). 

```
dart pub global activate melos
```

If `melos` is not found after activation, the Dart global executable directory is probably not on your `PATH`. Add it and open a new terminal:

- macOS/Linux: add `$HOME/.pub-cache/bin` to your `PATH`, for example `export PATH="$PATH:$HOME/.pub-cache/bin"` in your shell profile.
- Windows: add `%LOCALAPPDATA%\Pub\Cache\bin` to your `PATH` environment variable.

See the official Dart documentation on [running a script from your PATH](https://dart.dev/tools/pub/cmd/pub-global#running-a-script-from-your-path) for details. Verify that `melos` is on your `PATH` before continuing: run `command -v melos` on macOS/Linux or `where.exe melos` on Windows. This checks `PATH` directly without triggering dependency resolution inside the repository.

Bootstrap to initialize the workspace, link local packages together and install remaining package dependencies. 

```
melos bootstrap
```

Get all dependencies of packages

```
melos pub-get
```

**Step 6 -** Get all dependencies of the app

```
flutter pub get
```

**Step 7 -** Run the project by executing the below command

```
flutter run
```
