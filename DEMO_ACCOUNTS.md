# Demo accounts

Sign-in is mocked for the MVP, there is no backend. These are the only
accounts that work. They are **not shown anywhere in the app**; keep this file
handy when demoing.

Defined in `lib/features/auth/data/mock_auth_service.dart`.

## Van operator

| Field    | Value                        |
| -------- | ---------------------------- |
| Email    | `sunita@sehatfoundation.org` |
| Password | `arogya2026`                 |

Signs in as **Sunita Rawat**, Van operator, Sehat Foundation, rostered on van
`DL-MHV-014`.

## Admin / Organisation

| Field    | Value                        |
| -------- | ---------------------------- |
| Email    | `admin@sehatfoundation.org`  |
| Password | `arogya2026`                 |

Signs in as **Anil Mehra**, Programme manager, Sehat Foundation.

## Public user

No sign-in. Tapping **Public user** on the welcome screen enters as a guest.

## Continue with Google

Shown on the van operator sign-in, deliberately not wired up: there is no
Google project, no OAuth client and no backend to hold a token. Tapping it
says so and points back at email and password.

---

Wrong credentials are rejected with a readable message, so the error state is
demonstrable too: enter the right email with the wrong password.
