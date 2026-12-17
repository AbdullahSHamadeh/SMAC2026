# Family Compass web demo

[Open the demo](https://abdullahshamadeh.github.io/SMAC2026/) · [Flutter source](https://github.com/AbdullahSHamadeh/SMAC2026/tree/12cc8f36944c9ced7d5d35a06fc2489137258ce2/prototypes/prototype-2)

Built with Flutter 3.44.8 at revision 12cc8f36944c9ced7d5d35a06fc2489137258ce2. In the source directory run

```sh
flutter pub get --enforce-lockfile
flutter build web --release --no-pub --no-web-resources-cdn --base-href /SMAC2026/
```

The browser uses a simulated family and scripted examples. CanvasKit and the interface fonts are hosted alongside the build. The demo has no access to GPS, SMS or the separate backend.
