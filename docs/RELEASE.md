# Releasing Dressed to the x9s

Prepared on 28 December 2026, updated on 29 December 2026. The repository exists (private) and `master` is pushed. No tag, upload or CurseForge project exists yet.

## What is in the repository

| File | What it does |
|---|---|
| `.pkgmeta` | Tells the BigWigs packager the folder name (`DressedToTheX9s`), the changelog file (`CHANGELOG.md`) and what to leave out (docs, briefs, tools, the test and template packs) |
| `.github/workflows/release.yml` | On a pushed tag `v*`, runs the packager, which builds the zip, attaches it to a GitHub release and uploads it to CurseForge |
| `docs/CURSEFORGE.md` | A draft of the CurseForge description |
| `DressedToTheX9s.toc` | `## Version: @project-version@` becomes the tag; `## X-Curse-Project-ID: 1915125` is the CurseForge project |

## What the packager's pages said on 28 December 2026

| Fact | Status | Source |
|---|---|---|
| The game version comes from the TOC's `## Interface:` line when `-g` is not given; the README's own example lists 16001 | REPORTED | packager README |
| The packager's script maps interface `16???` to the game type `forever` and accepts `-g forever`; the workflow passes no `-g` and relies on the TOC | CONFIRMED 29 December 2026 | `release.sh` at the tag `v2` (newest tag v2.7.0) |
| The action is `BigWigsMods/packager@v2`; the checkout needs `fetch-depth: 0`; tags should be annotated | REPORTED | packager wiki, GitHub Actions workflow |
| Token names: `CF_API_TOKEN` and `GH_API_TOKEN` are current; `CF_API_KEY` and `GITHUB_OAUTH` are still read and marked deprecated. The workflow sets all four from the secret `CF_API_KEY` | CONFIRMED 29 December 2026 | `release.sh` at the tag `v2` |
| `manual-changelog` with `filename` and `markup-type: markdown` | REPORTED | packager wiki, Preparing the PackageMeta File |
| CurseForge lists the flavor "Forever" with the game version "1.60.1" under World of Warcraft; the packager asks CurseForge for the Forever versions and picks the one for the TOC's interface, or the nearest lower one | CONFIRMED 29 December 2026 (a live project's files, and `release.sh`) | still check the first upload: the file's page must say Forever |
| A tag with "alpha" in its name uploads an Alpha file, one with "beta" a Beta file, any other tag a Release file | CONFIRMED 29 December 2026 | `release.sh` at the tag `v2` |
| A project needs one Release file before it shows in the CurseForge app | REPORTED (CurseForge article of 24 September 2024) | support.curseforge.com, creating and submitting a project |
| Whether the packager can upload while the new project is still under review | UNKNOWN | if the upload is refused, upload the zip of the GitHub release by hand |
| What the packager does with `X-Curse-Project-ID: 0` | UNKNOWN (the README says `-p 0` unsets it); expect no CurseForge upload until the real ID is in | packager README |

## Steps, in order

1. Read the packager's README and wiki again, and CurseForge's upload rules and Blizzard's add-on policy.
2. Create the CurseForge project "Dressed to the x9s: Twink Planner" for WoW, paste `docs/CURSEFORGE.md` as its description, and note the project ID.
3. Put the ID in `DressedToTheX9s.toc` (`## X-Curse-Project-ID:`) and commit.
4. Done on 29 December 2026: the GitHub repository exists and `master` is pushed. Make it public before the release, so that players can open issues.
5. In the repository's settings, add the secret `CF_API_KEY` (a CurseForge API token), and allow workflows to read and write.
6. The GitHub issues address is set. There is no web form yet: when there is one, type its address in `UI/Feedback.lua` (`FORM_URL`), add it as the first line under "Feedback" in `README.md` and `docs/CURSEFORGE.md` (then update the description on CurseForge), and add it as a contact link in `.github/ISSUE_TEMPLATE/config.yml`.
7. Done for 0.1.0. For a later version, put its lines under a new heading above.
8. Tag and push: `git tag -a v0.1.0 -m "0.1.0"`, then `git push origin v0.1.0`.
9. Watch the workflow run. Check the zip: one folder `DressedToTheX9s`, no `briefs`, `docs`, `tools`, `Dev_Test.lua` or `Template.lua`, and a version in the TOC in place of `@project-version@`.
10. On CurseForge, check that the file is listed under the Forever game version. If it is not, set it by hand on the file and write down what the packager needed.

