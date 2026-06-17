# Mobile Network Troubleshooting

This is the current monorepo version of the old Capacitor Android network troubleshooting note.

## Core Rule

Capacitor packages built static assets. `VITE_*` values are compiled by Vite during `npm run build`.

Changing env files or GitHub variables after build does not change an installed APK.

## Local Phone Testing

Do not use `localhost` in an APK when the backend runs on your computer. On the phone, `localhost` means the phone.

Use one of:

- computer LAN IP, for example `http://192.168.1.23:8000/api/v1`
- phone hotspot network IP
- public test server

Set:

```env
VITE_API_BASE_URL=http://<host>:8000/api/v1
VITE_AGUI_BASE_URL=http://<host>:8000
```

Then rebuild and sync:

```powershell
npm --workspace apps/web run mobile:build:local
cd apps/web/android
.\gradlew.bat assembleDebug
```

## Debug Checklist

- Backend is running and bound to `0.0.0.0`.
- Phone browser can open `http://<host>:8000/health`.
- Router AP/client isolation is off, or you are using phone hotspot.
- Android cleartext settings allow HTTP for local testing.
- Built JS contains the expected host:

```powershell
Select-String -Path "apps\web\dist\assets\*.js" -Pattern "http://.*"
```

## Production Note

For production APK builds, use GitHub environment variables in `nutripaw-production` and the `Build Android APK` workflow. Do not commit production `.env` files.
