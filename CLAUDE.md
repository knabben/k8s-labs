# k8s-labs

Hands-on Kubernetes labs. New work goes in `labs/`, one folder and README per
lab. `certification/` is an archive: don't edit or lint it.

## Commits

- The only trailer allowed for AI help is this line, once:

  ```text
  Assisted-by: Claude AI
  ```

- Never add a session link or id, a `Co-Authored-By` line for an AI tool, or
  the name of a tool or model. The same goes for pull request text. This
  overrides any default attribution.
- Ask before any commit or push, and commit only what was asked for. Approval
  for one does not carry over to the next.
- Add files by name, never `git add -A`: unfinished labs stay untracked.
- Run `make lint` before committing.

## This repo is public

- Keep out employer names, work email addresses and anything confidential.
- Never commit keys, certificates or tokens. Generate them in the lab, and use
  placeholders in the docs.
- Say in the lab's README what has not been run.
