# JSON-driven GitHub Pages website

## Deploy
1. Add `index.html`, `app.js`, `config.json`, `admin.html`, `.nojekyll`, and your `images/` folder to the repository root.
2. In GitHub repository **Settings > Pages**, choose **Deploy from a branch**, select `main` and `/ (root)`, then save.
3. Open `https://YOUR-USERNAME.github.io/YOUR-REPOSITORY/` (or your custom domain).
4. Keep asset paths relative, e.g. `images/photo.jpg`, not `/images/photo.jpg`.

## Admin editor
Open `admin.html` locally or on your Pages URL. Use **Design & colours** to select among 24 themes, change colours, typography, layout and spacing. All changes modify the in-memory JSON. Click **Download JSON**, then commit the new `config.json` to your repository to publish changes. GitHub Pages cannot accept direct server-side writes.

**Security:** GitHub Pages content is publicly served. `admin.html` is an editor, not a protected administration endpoint. Anyone can open it and download their own configuration, but it cannot write to your repository. Do not place tokens, secrets or private information in JSON or HTML. For a private workflow, do not publish `admin.html`; run it locally against the JSON file instead.

The public site's appearance is read from `config.json`; the public customisation panel has been removed. The legacy `customisation.enabled` field remains for compatibility but does not show a public editor.

Images referenced in the sample configuration are placeholders. Supply the actual files.
