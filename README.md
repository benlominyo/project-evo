# Project EVO

A mobile app and website, in early development. The app opens on iPhone and Android, but it has no features yet.

## Run the app

You need Node 24 and the Expo Go app on your phone. The phone and computer must be on the same Wi-Fi.

```bash
cd mobile
npm ci
npx expo start
```

- **iPhone:** sign in to the same Expo account in Expo Go and on the computer with `npx expo login`. Then scan the QR code with the Camera app.
- **Android:** scan the QR code in Expo Go.

If the phone cannot connect, the Wi-Fi may block it. Connect the computer to the phone's hotspot and start again.

## Test the app

```bash
cd mobile
npm test
npm run typecheck
```

## License

All rights reserved. This is not an open-source project. See [LICENSE](LICENSE).

## Contributing

This repository accepts changes from the project team only. Team members: read [AGENTS.md](AGENTS.md) first.
