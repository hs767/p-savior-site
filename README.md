# P Savior public policy and support site

This directory is the complete, dependency-free GitHub Pages source for P Savior's bilingual public policy and support site. It intentionally contains no private product documents, credentials, internal screenshots or application code.

## Publication status

Approved for publication with an effective date of November 30, 2026. Run `tool/check-site.sh --release` before every deployment.

## Local review

From this directory:

```bash
python3 -m http.server 4173
```

Then review these routes in a desktop browser and mobile Safari:

- `http://localhost:4173/en/privacy/`
- `http://localhost:4173/en/terms/`
- `http://localhost:4173/en/support/`
- `http://localhost:4173/zh-cn/privacy/`
- `http://localhost:4173/zh-cn/terms/`
- `http://localhost:4173/zh-cn/support/`

Run the structural check:

```bash
sh tool/check-site.sh
```

## Proposed GitHub Pages deployment

After the user approves the final public file list and URL, create a dedicated **public** GitHub repository whose repository name determines the base URL:

- Project Pages: `https://<github-user>.github.io/<repo-name>`
- User/organization Pages: `https://<github-user>.github.io`

Copy only the contents of this `public-site/` directory into that repository. Do not copy `docs/`, `app/`, repository history, credentials, screenshots, or internal work records. In GitHub repository settings, select **Pages → Deploy from a branch → `main` / root**. No build action or third-party dependency is required.

Deployment checklist:

1. Optionally obtain independent legal review of the privacy policy and terms.
2. Run `sh tool/check-site.sh --release` and require a zero exit code.
3. Commit the exact approved files to the public repository and enable Pages.
4. Confirm all six HTTPS URLs return `200`, require no sign-in, and render in mobile Safari.
5. Set `PUBLIC_SITE_BASE_URL` to the base URL without a trailing slash when building P Savior.
6. Run the app-level legal release check and test every in-app link in English and Simplified Chinese.

## Rollback

Keep the last known-good commit hash. If a published change is wrong, revert the public repository to that commit and verify all six URLs again. Disabling Pages is a last resort because it breaks App Store and in-app links.

## Final URL contract

`PUBLIC_SITE_BASE_URL` remains unresolved until the repository owner and repository name are confirmed. It must be an HTTPS URL with no query, fragment or credentials. The App appends the six fixed paths listed above.
