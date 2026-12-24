# Platform-specific Additional Instructions

## Windows

Follow [Flutter's Windows setup guide](https://docs.flutter.dev/platform-integration/windows/setup). Install Visual Studio with **Desktop development with C++**, including the Windows SDK and CMake tools. Enable Developer Mode if Flutter reports that plugin symlinks are unavailable. Run `flutter doctor -v` and resolve Windows and Visual Studio errors.

### Generate the runner and verify the build

Run these commands in PowerShell from the repository root. Skip runner generation if `windows/Runner` already exists. Flutter can replace the workspace lockfile even with `--no-pub`, so preserve your current copy. The example apps have separate dependency resolution and may lack lockfiles.

```powershell
$ErrorActionPreference = 'Stop'
if (!(Test-Path windows/Runner)) {
    $backup = New-TemporaryFile
    Copy-Item pubspec.lock $backup.FullName -Force
    try {
        flutter create --platforms=windows --no-pub .
        if ($LASTEXITCODE -ne 0) { throw 'Windows runner generation failed' }
    } finally {
        Copy-Item $backup.FullName pubspec.lock -Force
        Remove-Item $backup.FullName
    }
}
flutter pub get --enforce-lockfile --no-example
if ($LASTEXITCODE -ne 0) { throw 'Check the Flutter SDK and workspace lockfile' }
flutter test --no-pub test/widgets/codegen_previewer_test.dart
if ($LASTEXITCODE -ne 0) { throw 'Previewer tests failed' }
flutter build windows --debug --no-pub
if ($LASTEXITCODE -ne 0) { throw 'Windows build failed' }
& .\build\windows\x64\runner\Debug\apidash.exe
```

### If CMake cannot extract the MDK SDK through a symlink

Use this workaround only for the [Windows x64 failure in fvp 0.35.2](https://github.com/foss42/apidash/issues/2067) with both `Cannot extract through symlink` and `Failed to extract mdk-sdk`. Run in Developer PowerShell with `cmake` on PATH. The commands use the real plugin directory recorded by Flutter and the default nightly download in the plugin's `cmake/deps.cmake`. The SDK is shared by projects using that cached plugin version.

```powershell
$ErrorActionPreference = 'Stop'
$plugins = Get-Content .flutter-plugins-dependencies -Raw | ConvertFrom-Json
$fvp = $plugins.plugins.windows | Where-Object name -eq 'fvp'
if (!$fvp.path -or (Split-Path $fvp.path.TrimEnd('\','/') -Leaf) -ne 'fvp-0.35.2') {
    throw 'Check the installed fvp version and its cmake/deps.cmake'
}
$dest = Join-Path $fvp.path 'windows'
$url = 'https://sourceforge.net/projects/mdk-sdk/files/nightly/mdk-sdk-windows-x64.7z'
$archive = New-TemporaryFile
try {
    Invoke-WebRequest "$url/download" -OutFile $archive.FullName -UseBasicParsing
    $md5 = (Invoke-RestMethod "$url.md5/download").Trim()
    if ($md5 -notmatch '^[0-9a-f]{32}$' -or
        (Get-FileHash $archive.FullName -Algorithm MD5).Hash -ne $md5) {
        throw 'Invalid or mismatched checksum. Stop and fetch both files again.'
    }
    cmake -E chdir $dest cmake -E tar xf $archive.FullName
    if ($LASTEXITCODE -ne 0 -or !(Test-Path (Join-Path $dest 'mdk-sdk/lib/cmake/FindMDK.cmake'))) {
        throw 'MDK SDK extraction failed'
    }
} finally {
    Remove-Item $archive.FullName
}
```

The nightly archive and checksum can change together. MD5 only checks the transfer and cannot authenticate the download. Retry the build and launch commands above.

## macOS

> To run Flutter apps on macOS refer to the [official macOS setup guide](https://docs.flutter.dev/platform-integration/macos/setup).

Install CocoaPods (First-Time Setup)

If this is your first time running API Dash on macOS, install CocoaPods to manage native plugin dependencies:

```bash
brew install cocoapods
pod setup (should return Setup completed)
```
Add below keys to `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements`.

```
	<key>com.apple.security.network.server</key>
	<true/>
	<key>com.apple.security.network.client</key>
	<true/>
	<key>com.apple.security.files.downloads.read-write</key>
	<true/>
	<key>com.apple.security.files.user-selected.read-write</key>
	<true/>
```

If not added, you can encounter a network connection error similar to the following while running your Flutter app on macOS:

```
ClientException with SocketException: Connection failed (OS Error: Operation not permitted, errno = 1)
```

You can read more [here](https://docs.flutter.dev/platform-integration/macos/building#setting-up-entitlements)

In case you are having a local build failure on macOS due to "audio_session" do check out issue https://github.com/foss42/apidash/issues/510 for solution.

## Android

In case you are targeting the Android API level <21 or the project and the libraries it references exceed 65,536 methods, you encounter the following build error that indicates your app has reached the limit of the Android build architecture:
  
```
trouble writing output:
Too many field references: 131000; max is 65536.
You may try using --multi-dex option.
```

OR

```
Conversion to Dalvik format failed:
Unable to execute dex: method ID not in [0, 0xffff]: 65536
```

To solve this problem, add the `multiDexEnabled true` line to the `defaultConfig` section in `android/app/build.gradle file`

```
android {
    ...
    defaultConfig {
        ...
        multiDexEnabled true
    }
}
```

For more information on multidex support, you can refer to the Android developer guide on [Configuring Multidex](https://developer.android.com/studio/build/multidex).

If you are experiencing build failure issues while debugging due to Gradle/JDK/AGP version resolving try upgrading the gradle version by CLI command

```
gradle wrapper --gradle-version <latest compatible version>
```

In case the above command fails, edit the Gradle distribution reference in the `gradle/wrapper/gradle-wrapper.properties` file. The following example sets the Gradle version to 8.8 in the `gradle-wrapper.properties` file.

```
...
distributionUrl = https\://services.gradle.org/distributions/gradle-8.8-bin.zip
...
```

Upgrade AGP by specifying the plugin version in the top-level `build.gradle` file. The following example sets the plugin to version 8.8.0 from the `build.gradle` file:

```
plugins {
...
id 'com.android.application' version '8.8.0' apply false
id 'com.android.library' version '8.8.0' apply false
... 
}
```

For more information on:
- Gradle and Java version compatibility, you can refer to [Compatibility Matrix](https://docs.gradle.org/current/userguide/compatibility.html).
- Gradle and Android Gradle Plugin compatibility, you can refer to [Update Gradle](https://developer.android.com/build/releases/gradle-plugin).

Note : It is highly recommended that always ensure gradle and agp versions are compatible with your JDK version not the vice-versa and having at least JDK 17 is recommended.

If the audio/MP3 preview keeps loading or fails to play on Android, you may see an error similar to:

```text
HttpDataSource$CleartextNotPermittedException: Cleartext HTTP traffic to 127.0.0.1 not permitted
```

This happens because `just_audio` uses a local HTTP proxy on `127.0.0.1` to serve `StreamAudioSource` audio bytes to the Android player. Starting with Android 9 (API 28), cleartext traffic is blocked by default, so the proxy request is rejected.

To fix this, add a Network Security Config that permits cleartext traffic only for localhost. Create the file `android/app/src/main/res/xml/network_security_config.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">127.0.0.1</domain>
    </domain-config>
</network-security-config>
```

Then reference it in the `<application>` tag in `android/app/src/main/AndroidManifest.xml`:

```xml
<application
    ...
    android:networkSecurityConfig="@xml/network_security_config">
```

Alternatively, you can enable cleartext traffic globally by adding `android:usesCleartextTraffic="true"` to the `<application>` tag, but this is less secure.

For more information, see the [just_audio Android setup guide](https://pub.dev/packages/just_audio).

## Web  

If you're building a Flutter app for the web, you may encounter a build error like:  

```
Launching lib/main.dart on Chrome in debug mode...
../../../.pub-cache/hosted/pub.dev/printing-5.13.4/lib/printing_web.dart:218:16: Error: 
A value of type 'JSString' can't be assigned to a variable of type 'String'.
              .toJS;
               ^
Failed to compile application.
```

This happens because `.toJS` is no longer required for converting Dart strings to JavaScript strings in recent Dart versions.  

> [!WARNING]  
> The following fix involves modifying a file in your local pub cache (`.pub-cache`). This is a temporary workaround. Your changes will be lost if you clear your cache or set up the project on a new machine. Use with caution.

**Fix:**  
Update the `printing_web.dart` file in the cached `printing` package by removing `.toJS` as done in the PR [here](https://github.com/DavBfr/dart_pdf/pull/1739/files)

```dart
script.innerHTML =
    '''function ${_frameId}_print(){var f=document.getElementById('$_frameId');f.focus();f.contentWindow.print();}'''
        .toJS;
```

Change it to:  
```dart
script.innerHTML =
    '''function ${_frameId}_print(){var f=document.getElementById('$_frameId');f.focus();f.contentWindow.print();}''';
```

Read more about it here - https://github.com/DavBfr/dart_pdf/issues/1791
