# Conventions

**These are the conventions of this project (Volunteer Connect).**

## Branch Naming

- Format: `<type>/<short-description>`.
- Types: `feature`, `fix`, `docs`, `chore`.
- Ex:
  - `feature/opportunity-filter`
  - `fix/auth-login-error`
  - `docs/conventions`
  - `chore/restructure-project`
- Only use `lowercase` and `-` when naming branches.
- Never commit directly into the `main` branch. Split changes into branches and create pull requests to combine them.

## Commit Rule

- Format: `<type>(<scope>): <description>`.
- Types: `feat`, `fix`, `docs`, `chore`.
- Common scopes: `ui`, `auth`, `activity`, `team`, `admin`, `supabase`, `core`, `docs`, `chore`.
- Ex:
  - `fix(ui): resize the search icon on explore page`
  - `fix(supabase): update RLS policy for opportunities table`
  - `feat(activity): add category filter on explore screen`
  - `docs(conventions): add team git and folder conventions`

## Merge Method

- Use the `Squash and merge` method.
- This merge method lets the merge history and commit graph look clean.
- **ALWAYS DELETE THE MERGED BRANCH AFTER MERGING**

## Project Structure (`lib/`)

- `core/`: App-wide config, theme, and global state.
- `models/`: Data models (`activity`, `team`, etc.).
- `services/`: Backend / Supabase integrations and external API calls.
- `widgets/`: Reusable UI components shared across multiple screens.
- `screens/<feature>/`: Feature screens grouped by domain (`auth`, `home`, `activity`, `team`, `account`, `admin`).
