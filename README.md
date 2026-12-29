# MovableInk Cordova SDK

This is a Cordova bridge for the MovableInk iOS and Android SDKs

## Installation

```sh
npm install @movable/cordova-sdk
```

### iOS requirements

From version 3.0.0, the plugin is installed on iOS as a Swift package. It
requires cordova-ios 8.2.0 or later, and it no longer uses CocoaPods. Apps on
older cordova-ios versions can stay on version 2.2.0.

The plugin receives deep links and universal links from Cordova, so you do not
need to change your `AppDelegate` or `SceneDelegate`.

Read more at
[MovableInk Documentation](https://sdk-mobile.movableink.com/sdk_wrappers/Cordova/)

