# DOORAK — Investor Demo

**حجزك.. في مكانك**  
DOORAK is a Flutter prototype for discovering barbershops, booking appointments, and managing a live waiting queue.

## Investor demo scope

This branch is a presentation prototype, not a production service. It opens directly into a demo experience and includes three switchable roles:

- **Customer:** browse sample barbershops and create a simulated booking.
- **Barber:** review sample appointments and interact with the demo queue.
- **Admin:** review illustrative platform metrics, salons, and activity.
- **Language:** Arabic-first interface with an English toggle.
- **Visual identity:** dark navy, gold, and white.

All names, salons, appointments, ratings, and dashboard figures are sample data. Booking actions update local in-memory demo state only. Nothing is sent to a server or persisted.

## Run locally

Requirements: Flutter SDK compatible with Dart 3.5.3 or newer.

```bash
flutter pub get
flutter run
```

No Firebase project or credentials are required for the investor demo entry point. The original Firebase-oriented feature files remain in the repository for later evaluation; they are not initialized by the demo entry point.

## Branches

- `master`: preserved original Boska fork.
- `doorak-investor-demo`: DOORAK investor presentation prototype.

## Important

This prototype has not yet been built or device-tested in this workflow. The sample metrics are illustrative and must not be presented as actual business traction. Review the upstream project's license and asset rights before commercial distribution.
