# Task brief: <id>

- Role: implementation / review
- Project and base commit: <repository path>, <sha>
- Goal:
- Acceptance command (run from the checkout root):
- Permitted paths (a path ending in `/` covers its directory):
- Starting point: the base commit. For a task that builds on an earlier commit, first run `git merge --ff-only <sha>`.
- Rules: do not push, open a pull request or merge. Implementation: commit locally and stay within the permitted paths. Review: do not edit, and do not check out the commit in the shared checkout.
- Report: use the format in REPORT.md. Review tasks return `LAND` or `HOLD` for the exact commit, with each finding labelled `blocking` or `non-blocking`, and its file and line.
