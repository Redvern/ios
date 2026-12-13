# redvern for ios

a small ios app for flackle. it puts flackle.com/app in a native swiftui shell with the redvern mark,
a real top bar, pull to refresh, and a share menu. the redvern mods run inside the page, so you get
the same plugins, themes and quickcss as the desktop app. the login stays in the app, so you sign in once.

this is a client for flackle, not an official flackle app.

## what you get

- the redvern hummingbird in the top bar and the app icon
- flackle.com/app in a wkwebview, with cookies kept between launches
- the redvern mods: 28 plugins, the built-in developer badge, themes, quickcss and the settings tab; every plugin starts off
- the redvern theme, available in themes, off by default
- a native top bar: reload, share, open in safari, copy link, forward, about
- a redvern settings item that opens the mod panel
- pull to refresh, a load bar, and an offline card with a retry button
- file uploads use webkit's own photo and file picker
- links to other apps (mailto, discord, tel) open in the right app
- dark theme, iphone and ipad

## open it

you need a mac with xcode 16 and ios 17 or newer.

1. `open Redvern.xcodeproj`
2. pick your team under Signing and Capabilities
3. pick your iphone and press run

## the ipa

a mac cannot sign an app for your phone without your apple account, so this repo builds an
**unsigned** ipa in github actions and puts it on the releases page:

- open the [releases page](https://github.com/Redvern/ios/releases/latest)
- download `Redvern-unsigned.ipa`

the actions tab also keeps the same file as `Redvern-unsigned-ipa`.

then sign it on your phone or pc with [sideloadly](https://sideloadly.io) or [altstore](https://altstore.io).
xcode can also sign it for you if you build from source.

the ipa is not on the app store. apple usually rejects a plain web wrapper (guideline 4.2), so this
is a sideload build.

## structure

```
Redvern/
  RedvernApp.swift     app entry
  RootView.swift       top bar, load bar, error states
  BrowserModel.swift   webkit navigation, cookies, links
  WebView.swift        wkwebview and pull to refresh
  MobileMode.js        phone layout for the flackle web app
  RedvernMods.js       the mods bundle, built from Redvern/app
  AboutView.swift      about sheet
  Theme.swift          colours
  Assets.xcassets      app icon, brand mark, accent colour
Redvern.xcodeproj
.github/workflows/ios.yml
```

## mods

`Redvern/RedvernMods.js` is generated from the app repo. after a mod change, run this in
`Redvern/app`, then copy the file into `Redvern/` here and commit both repos:

```sh
npm run buildIos
cp dist/RedvernMods.js ../ios/Redvern/RedvernMods.js
```

the phone layout stays in `MobileMode.js`, so the mods bundle leaves the mod's own mobile
mode off. mod settings are saved in the web view's local storage.

## licence

gpl-3.0, same as the redvern app.
