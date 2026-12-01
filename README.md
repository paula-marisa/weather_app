# Weather App

Flutter learning project for looking up current weather and forecasts by city, with dynamic backgrounds, Lottie animations, PT/EN localisation, loading states and error handling.

**Technologies:** Dart, Flutter, Provider, Lottie, HTTP and the OpenWeatherMap API.

## Run locally

Requires Flutter with Dart 3.7.2 or newer compatible SDK and an OpenWeatherMap key.

```bash
flutter pub get
flutter run --dart-define=OPENWEATHER_API_KEY=YOUR_NEW_KEY
```

For local configuration, create an untracked `weather.local.json` containing `{"OPENWEATHER_API_KEY":"YOUR_NEW_KEY"}`, then use:

```bash
flutter run --dart-define-from-file=weather.local.json
```

**Security:** revoke the previously committed key in the [OpenWeatherMap account](https://home.openweathermap.org/api_keys). Removing it from the latest source does not remove it from Git history. Do not commit keys or publish builds containing a personal key. Dart defines avoid committing secrets but are recoverable from client builds; production apps should call a server-side proxy holding the key, with appropriate access controls and rate limits. The present app is a local learning prototype, not a production deployment.

The current-weather endpoint and geocoding are separate from the legacy One Call 2.5 forecast endpoint used by this prototype; access to forecasts depends on the provider's API version and subscription. No live API test is implied.

## Structure

- `lib/services/`: weather API requests.
- `lib/models/`: weather and forecast models.
- `lib/providers/`: weather state and locale.
- `lib/ui/`: interface and widgets.
- `assets/animations/`: Lottie animations.

Run `flutter analyze` and `flutter test` before publishing a build.
