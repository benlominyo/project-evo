# Project EVO instructions

These rules apply to everyone, human or agent, working in this repository.

## This repository is public

- Never commit names or contact details of teammates or users, meeting notes,
  internal documents, credentials, or real user data.
- Product designs, implementation plans and roadmaps live in the private
  project archive. Do not copy them into files, commit messages, pull requests
  or issues here.
- `.gitignore` blocks everything at the root unless it is listed. Add a new
  top-level path on purpose, in its own reviewed change. Never use `git add -f`.
- The owner personally reviews every change to `.gitignore` or `.github/`. A
  pull request can loosen the checks that run on it, so a green check is not
  enough.
- Set your Git `user.name` to your GitHub username. Do not put people's names in
  branch names.
- Commit with your GitHub noreply email address. Never push with `--no-verify`.
- If something private is pushed, tell the owner at once. Deleting it in a
  later commit does not remove it from history.

## Set up the push guard

The guard stops a push that contains private information. Run both commands in
every new clone. The word list comes from the private project archive.

```bash
git config core.hooksPath .github/hooks
git config evo.privateTerms /path/to/private-terms.txt
```

After changing the guard, run `bash .github/check-commits.test.sh`.

## Privacy and security

- Use synthetic data in development, tests, examples and screenshots.
- Clients hold only the public Supabase key. Never put the service-role key in
  `mobile/`, `web/`, or a workflow.
- Every table has row-level security, with tests for each kind of user.
- Do not log personal data, tokens or API payloads.
- Do not add analytics, advertising trackers or device location.

## Working method

- Read the approved design in the private archive before changing behavior.
- One branch and pull request per change. Write the failing test first.
- Prefer the smallest change that fully solves the task.
- Report only checks that were actually run.
