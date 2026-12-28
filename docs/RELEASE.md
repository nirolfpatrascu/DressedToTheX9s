# Releasing Dressed to the x9s

Prepared on 28 December 2026. Nothing here has been run: no repository, tag, upload or CurseForge project exists yet. Every step below is Florin's.

## What is in the repository

| File | What it does |
|---|---|
| `.pkgmeta` | Tells the BigWigs packager the folder name (`DressedToTheX9s`), the changelog file (`CHANGELOG.md`) and what to leave out (docs, briefs, tools, the test and template packs) |
| `.github/workflows/release.yml` | On a pushed tag `v*`, runs the packager, which builds the zip, attaches it to a GitHub release and uploads it to CurseForge |
| `docs/CURSEFORGE.md` | A draft of the CurseForge description |
| `DressedToTheX9s.toc` | `## Version: @project-version@` becomes the tag; `## X-Curse-Project-ID: 0` must become the project's ID |

## What the packager's pages said on 28 December 2026

| Fact | Status | Source |
|---|---|---|
| The game version comes from the TOC's `## Interface:` line when `-g` is not given; the README's own example lists 16001 | REPORTED | packager README |
| `-g` has no documented value for Forever (the workflow no longer passes `-g forever`) | REPORTED | packager README |
| The action is `BigWigsMods/packager@v2`; the checkout needs `fetch-depth: 0`; tags should be annotated | REPORTED | packager wiki, GitHub Actions workflow |
| Token names: `CF_API_KEY` and `GITHUB_OAUTH` (wiki) or `CF_API_TOKEN` and `GH_API_TOKEN` (README) | CONFLICTING: the workflow sets all four | both |
| `manual-changelog` with `filename` and `markup-type: markdown` | REPORTED | packager wiki, Preparing the PackageMeta File |
| How CurseForge names the Forever game version, and whether the packager's upload picks it for interface 16001 | UNKNOWN | check on the first upload: the file's page must say Forever |
| What the packager does with `X-Curse-Project-ID: 0` | UNKNOWN (the README says `-p 0` unsets it); expect no CurseForge upload until the real ID is in | packager README |

## Steps, in order

1. Read the packager's README and wiki again, and CurseForge's upload rules and Blizzard's add-on policy.
2. Create the CurseForge project "Dressed to the x9s: Twink Planner" for WoW, paste `docs/CURSEFORGE.md` as its description, and note the project ID.
3. Put the ID in `DressedToTheX9s.toc` (`## X-Curse-Project-ID:`) and commit.
4. Create the GitHub repository and push `master` (or rename it to `main` first).
5. In the repository's settings, add the secret `CF_API_KEY` (a CurseForge API token), and allow workflows to read and write.
6. Type the two feedback addresses: in `UI/Feedback.lua` (`FORM_URL`, `ISSUES_URL`), and in place of `FORM_ADDRESS` and `ISSUES_ADDRESS` in `README.md` and `docs/CURSEFORGE.md` (then update the description on CurseForge). In `.github/ISSUE_TEMPLATE/config.yml` replace the whole `url` with the form's address. Commit and push.
7. Move the "Unreleased" lines of `CHANGELOG.md` under a heading for the version.
8. Tag and push: `git tag -a v0.1.0 -m "0.1.0"`, then `git push origin v0.1.0`.
9. Watch the workflow run. Check the zip: one folder `DressedToTheX9s`, no `briefs`, `docs`, `tools`, `Dev_Test.lua` or `Template.lua`, and a version in the TOC in place of `@project-version@`.
10. On CurseForge, check that the file is listed under the Forever game version. If it is not, set it by hand on the file and write down what the packager needed.

How a tag name decides the release type (alpha, beta, release) is UNKNOWN: it is not on the pages read. Use plain version tags until it is checked.
