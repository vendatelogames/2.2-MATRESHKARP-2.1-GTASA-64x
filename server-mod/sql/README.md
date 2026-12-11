# RODNOI RP SQL

Database migrations live in `migrations/` and are applied in ascending numeric order.

- `001_initial_schema.sql`: accounts, character slots and revocable launcher sessions.

Use a dedicated least-privilege database user. Back up the database before migrations. Never commit production credentials, database dumps, passwords or raw session tokens.
