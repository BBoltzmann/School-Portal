# Fictional sandbox seed

`backend/schema/seed-fictional-school.sql` creates the fictional Lumen Heights
Academy (`lumen-heights`) with idempotent inserts. It creates its three user
accounts **without passwords**. Re-running the seed does not reset existing
accounts or their passwords.

The first version of the seed contained incorrectly encoded password hashes.
Those hashes were removed from the current seed and cleared from the three
fictional sandbox users. The original hashes remain in the public Git history;
do not reuse the former password. No seeded account can sign in until a password
is set and the deployed API has been verified.

## Initialize credentials securely

On a trusted machine or isolated service with .NET 10 and database access, use
`SchoolPlatform.Operator` and inject the sandbox connection string through a
server-side secret store as `ConnectionStrings__DefaultConnection`. Never put
it in Git, shell history, or logs. See `docs/operator-password-reset.md`.

For each of the following fictional users, run the command below first with
`--dry-run`, confirm the matching tenant and active membership, and then run it
without `--dry-run`. The operator tool prompts without echoing the password;
choose a different strong password per user, store it in an approved secret
manager, and never put it in command-line arguments or logs.

```sh
dotnet run --project backend/src/SchoolPlatform.Operator -- \
  reset-school-user-password --school-slug lumen-heights \
  --email amara.okonkwo@lumenheights.example --dry-run
```

Repeat for `daniel.osei@lumenheights.example` and
`adaeze.nwosu@lumenheights.example`. The tool uses the app's
`PasswordHasher<User>` and rotates the security stamp. This has not yet been
run against the hosted sandbox because no authorized .NET host is connected.
Do not enable or expose the unauthenticated Development-only
`/api/platform/set-initial-password` endpoint on a public server.
