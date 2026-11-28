# Pirry Ledger Standard

Standard is the Android app staff use on tablets to issue invoices, collect payments and record debt at Pirri. Franklin directs product and course decisions. Explain each design choice in terms he can demonstrate with the affected workflow.

## Scope and sources

- Start with the current branch, working tree, `README.md` and the project rules in `../../pirry-ledger-backend/AGENTS.md`. For course work, consult the backend's current iteration, requirements index and cited requirements. Preserve requirement IDs and the professor's Spanish wording. The assignment brief takes precedence.
- Before implementing a requirement, agree with Franklin on the affected files, any design choices and the evidence for each acceptance criterion. Keep changes within the approved repository and scope.
- Standard consumes the Flutter package `pirry_ledger_core` at the Git revision pinned in `pubspec.yaml`. Check that revision when inspecting shared behavior in `../pirry-ledger-core`. Obtain approval before updating the dependency or editing Core, Admin or the backend.

## Working on Standard

- For billing changes, trace the backend contract through the shared API client, `lib/providers.dart`, the repository and models in `lib/features/billing/data`, and the affected screen in `lib/features/billing/presentation`. After a payment, debt registration or item edit, check what the operator sees when returning to the invoice history.
- The backend authorizes each operation and determines invoice state. Show success after server confirmation. On rejection, preserve the last confirmed state and explain the outcome in Spanish. Delivery is an invoice attribute set at issuance.
- For access changes, follow shared authentication through Standard's token-storage override in `lib/main.dart` and the redirects in `lib/app.dart`. Preserve session isolation from Admin. Never read `.env` or expose credentials in logs, fixtures or messages.
- Follow the catalog photo contract in `README.md` and ADR 015. Use the server revision as the sync cursor, download signed URLs without the session token and validate the local copy against the server's SHA-256. Staff must still be able to sell when photos are unavailable.
- Use English production identifiers and Spanish test names, comments, user-visible messages and course deliverables. Verify layout and touch changes on the relevant tablet size and orientation.

## Branch and pull request workflow

- `develop` is the integration branch for tested changes. Never commit directly to `develop`.
- For each feature, fix or other change, create a fresh, dedicated branch from the current tip of `develop`. Make all commits for that change on its branch.
- Complete and test the change on its branch, then open a pull request from that branch into `develop`. Every change enters `develop` through this route. Start the next change on its own branch from `develop`.
- `main` is production. Never commit directly to `main`. Release only through a pull request from `develop` into `main`.

## Verification and delivery

- Use Standard's Flutter analyzer configuration and the tests relevant to the change. For new behavior, demonstrate that the test fails for the expected reason before it passes. For rejected operations, check both the error and the resulting data. Record the command, who ran it, the result and any pending device verification.
- Follow the project's English branch and commit conventions, include the applicable requirement ID and propose the commit to Franklin. Pushes and PRs require authorization for Standard.
- Ship the required course evidence with the change. Coordinate documentation that lives in another repository and obtain approval before writing an ADR. Use the four Spanish PR headings in order: `Qué cambia`, `Por qué`, `Cómo probarlo`, `Qué NO incluye`.
