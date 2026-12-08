APP LAUNCHER ICON ASSETS

Included:
- app_icon_1024.png: master 1024x1024 icon
- android/: Android legacy density icons plus adaptive launcher icon resources
- ios/Runner/Assets.xcassets/AppIcon.appiconset/: iOS AppIcon images and Contents.json

FLUTTER INTEGRATION
1. Copy android/app/src/main/res/mipmap-* and android/app/src/main/res/values/ic_launcher_background.xml
   into your Flutter project's android/app/src/main/res/ folder.
2. Copy ios/Runner/Assets.xcassets/AppIcon.appiconset/ into
   your Flutter project's ios/Runner/Assets.xcassets/AppIcon.appiconset/ folder.
3. Rebuild the app:
   flutter clean
   flutter pub get
   flutter run

If your project uses a custom launcher-icon setup or a newer Android resource structure,
keep your existing package configuration and merge these resources rather than replacing
unrelated files. Review the icon on actual devices before release.
