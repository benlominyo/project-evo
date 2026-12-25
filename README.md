# Project EVO

A mobile app and website, in early development. The app is built for iPhone and Android, but it has no features yet.

## Run the app

You need Node 24 and Expo Go version 58 on your phone. The phone and computer must be on the same Wi-Fi.

```bash
cd mobile
npm ci
npx expo login
npx expo start
```

- **iPhone:** sign in to Expo Go with the same Expo account you used for `npx expo login`. Scan the QR code with the Camera app, and allow local network access when asked.
- **Android:** scan the QR code in Expo Go. You can skip `npx expo login`.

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
