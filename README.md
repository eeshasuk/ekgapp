# CardioLyte Flutter

Flutter translation of the provided CardioLyte wireframe, with:

- landing, lead setup, live monitoring, analysis, history, and FAQ screens
- a landscape monitoring dashboard with start, stop, and save controls
- locally saved ECG sessions using `shared_preferences`
- ECG measurement formulas for heart rate, RR, PR, QRS, QT, and QTc

## Run locally

1. Install the Flutter SDK.
2. Open this folder in VS Code.
3. If you need native platform folders, run:

```bash
flutter create .
```

4. Fetch packages:

```bash
flutter pub get
```

5. Start the app:

```bash
flutter run
```

## Notes

- The app currently uses a synthetic ECG generator so the UI and analysis flow can be exercised without hardware.
- The simulation and analysis logic live under `lib/services/` so you can later swap in real sensor input with minimal UI changes.

