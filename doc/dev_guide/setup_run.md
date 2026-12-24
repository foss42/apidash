# How to run API Dash locally?

**Step 1 -** Fork the project.

**Step 2 -** Create a clone of the forked project on your computer to run it locally.

**Step 3 -** Based on your desktop environment, enable Windows, macOS, or Linux for the project. Select the same target device.  
For Windows, follow the [Windows runner instructions](platform_specific_instructions.md#windows) instead of the generic command below to preserve `pubspec.lock`. For other platforms, choose `macos`, `linux`, `android` or `ios`.

```bash
flutter create --platforms=<platform> .
```

**Step 4 -** Check [Platform Specific Instructions](https://github.com/foss42/apidash/blob/main/doc/dev_guide/platform_specific_instructions.md) to add required platform specific configurations.   

**Step 5 -** Setup melos

As API Dash is a monorepo with multi-package architecture we use [melos](https://pub.dev/packages/melos). 

```
dart pub global activate melos
```

Run `command -v melos` (macOS/Linux) or `where.exe melos` (Windows) to check that your shell can find Melos. If no path is returned, add the directory shown in Dart's activation warning to `PATH` and retry in a new terminal.
On macOS and Linux, the default directory is `$HOME/.pub-cache/bin`. See [Dart's PATH instructions](https://dart.dev/tools/pub/cmd/pub-global#running-a-script-from-your-path) for platform-specific steps.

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
