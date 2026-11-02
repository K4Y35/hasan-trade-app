# Hasan Trade app

Flutter shop and Superadmin app for [Hasan Trade Electronics](https://hasantrade.com.bd). It talks to the existing Hasan Trade BD API (`hasan trade bd`).

## Run

Start the API from `hasan trade bd` (`pnpm dev`, API on port 4000), then:

```bash
cd hasan-trade-app
flutter pub get
flutter run
```

iPhone Simulator uses `http://127.0.0.1:4000`. Android emulator uses `http://10.0.2.2:4000`.

On a real iPhone, set the Shop API URL in Account to your Mac’s LAN IP:

```bash
flutter run --dart-define=API_URL=http://192.168.0.10:4000
```

## What’s in the app

**Customers:** catalog, filters, product gallery and variants, cart, COD checkout, coupons, wishlist, compare, reviews, warranty lookup/claim, about, services, contact, legal pages, forgot password, and edit profile.

**Staff / Superadmin:** sign in with an admin account to open the in-app panel (dashboard, orders, status updates, order alerts). You can jump back to the customer shop without logging out.

Live bKash/Nagad, POS, catalog editing, and the rest of website admin stay on the desktop admin.
