# Development Prompt: JSON-Driven GitHub Pages Website and Configuration Editor

## Objective

Build a complete, modern, responsive, accessible website hosted on **GitHub Pages**, with a separate graphical administration editor. All public content, pages, navigation, images, news, social links, and appearance must be controlled by **one `config.json` file**. The public website must not expose appearance-editing controls. The admin editor must offer the same comprehensive design controls previously available on the public website, including **24 colour themes**, individual colour pickers, layout and typography controls, and a live preview.

**Deliver a working, downloadable ZIP, not a mockup, outline, or isolated snippets.** Implement all files, test them, and document any untested behaviour honestly.

## 1. Technical constraints and architecture

- Use semantic HTML5, CSS3, vanilla JavaScript (ES6+) and JSON only. No React, Vue, Angular, jQuery, Bootstrap, external CDNs, Node.js runtime, PHP, or ASP.NET backend.
- Host the public website on GitHub Pages, either at `https://USERNAME.github.io/` or a project URL such as `https://USERNAME.github.io/REPOSITORY/`, with optional custom domain.
- Use **relative URLs** (`./config.json`, `./app.js`, `images/photo.jpg`) and never assume deployment at the domain root. Preserve compatibility with IIS virtual directories as a secondary deployment option.
- No credentials, tokens, private data, or secrets in public HTML, JavaScript or JSON.
- Treat GitHub Pages as read-only static hosting: **the browser cannot directly overwrite repository files**. Do not misrepresent downloading or local saving as publishing.
- Public website and admin editor should share a documented JSON schema, but have separate rendering and styling code.
- Prefer no build step. Include `.nojekyll` for predictable static publication.
- Support current Edge, Chrome, Firefox and Safari on desktop and mobile.

### Deliverable structure

```text
website/
  index.html
  admin.html
  app.js
  admin.js
  styles.css
  admin.css
  config.json
  .nojekyll
  README.md
  images/
    example1.jpg
    example2.jpg
    example3.jpg
```

Provide real example assets or explicitly identify example image paths as placeholders. No generated HTML/JS/CSS files may be empty. Ensure scripts and styles actually load.

## 2. Configuration schema

`config.json` is the **single source of truth**. It must contain:

```json
{
  "site": {
    "name": "North",
    "suffix": "Studio",
    "description": "A creative community space",
    "copyright": "© 2026 North Studio",
    "eyebrow": "Welcome",
    "badge": "Explore our community"
  },
  "customisation": {
    "enabled": false
  },
  "design": {
    "theme": "Violet",
    "accent": "#6758e8",
    "accent2": "#38bdf8",
    "background": "#f4f6fa",
    "surface": "#ffffff",
    "textColor": "#172033",
    "mutedColor": "#64748b",
    "layout": "side",
    "style": "soft",
    "density": "normal",
    "align": "left",
    "font": "system",
    "motion": "on",
    "radius": 18,
    "scale": 100,
    "columns": 3,
    "ratio": "4/3"
  },
  "socials": {
    "heading": "Follow us",
    "links": [
      {"platform": "Facebook", "url": "https://www.facebook.com/", "enabled": true},
      {"platform": "Instagram", "url": "https://www.instagram.com/", "enabled": true}
    ]
  },
  "pages": [
    {"id": "home", "order": 0, "type": "home", "label": "Home", "enabled": true, "content": {}},
    {"id": "timetable", "order": 1, "type": "information", "label": "Timetable", "enabled": true, "content": {}},
    {"id": "contact", "order": 2, "type": "information", "label": "Contact", "enabled": true, "content": {}},
    {"id": "images", "order": 3, "type": "images", "label": "Images", "enabled": true, "content": {}},
    {"id": "news", "order": 4, "type": "news", "label": "News", "enabled": true, "content": {}}
  ]
}
```

The sample above illustrates the top-level schema; **the delivered `config.json` must populate every page's `content` with realistic examples** using the schemas below. Unknown optional properties must survive admin import/edit/export. Validate types and required properties before rendering or exporting. Keep `customisation.enabled` for backward compatibility, but the **public appearance panel must always be absent** in this GitHub Pages version; explain that this legacy flag does not enable a public editor.

## 3. JSON-controlled pages and navigation

Each page has a unique, stable `id`, integer `order`, supported `type`, navigation `label`, `enabled` boolean and type-specific `content`.

- Generate navigation from enabled pages, sorted by ascending `order` (`0` first).
- Add, remove, duplicate, enable, disable, rename and reorder pages using admin forms, without editing HTML.
- Reject duplicate IDs, unsupported types, invalid orders and broken internal links; offer a way to repair references when deleting a page.
- Prefer accessible drag-and-drop ordering with **Move up / Move down** and numeric order fields as alternatives.
- Disabled pages must not appear in navigation or be reachable via the site's normal page routing.
- Provide a sensible default page, normally the first enabled `home` page; handle no enabled pages gracefully.
- Support deep links with a relative URL hash such as `#page=news`, and browser back/forward navigation. Do not break project-site URLs.
- Use a page-type-specific admin form, not a raw JSON textarea as the primary editor.

## 4. Home page type

Keep the existing modern hero layout: eyebrow, large heading, description, decorative symbol or optional hero image, CTA button, responsive cards, and the most recent news preview.

```json
{
  "eyebrow": "Welcome to our space",
  "title": "Make room for something great.",
  "description": "Discover our activities and community.",
  "heroSymbol": "✳",
  "heroImage": "images/hero.jpg",
  "button": "Explore images",
  "buttonTarget": "images",
  "sectionTitle": "Explore our pages",
  "cards": [
    {"symbol": "◈", "title": "Gallery", "description": "See our work.", "target": "images"},
    {"symbol": "◷", "title": "Timetable", "description": "See what's on.", "target": "timetable"}
  ],
  "latestNewsTitle": "Latest news",
  "latestNewsPage": "news"
}
```

- Cards and CTA link to configured page IDs; admin uses a dropdown of enabled/available pages.
- Show the highest-numbered article from the configured news page, with number, date, title, subject, a short text excerpt and a **Read more** link.
- Handle missing news pages and empty article lists gracefully. Never rely on article date for newest ordering.
- Let editors add/remove/reorder cards and edit each card's symbol, title, description and destination.

## 5. Information page type

An information page contains an ordered array of heterogeneous sections. Support at least `text`, `contact`, `timetable`, `heading`, and `imageText` section types.

Example:

```json
{
  "eyebrow": "Plan your week",
  "title": "Timetable",
  "description": "Activities and opening times.",
  "sections": [
    {
      "type": "timetable",
      "heading": "Weekly activities",
      "columns": ["Day", "Time", "Activity"],
      "entries": [
        {"day": "Monday", "time": "09:00–11:00", "activity": "Creative workshop"},
        {"day": "Friday", "time": "10:00–12:00", "activity": "Community session"}
      ]
    },
    {
      "type": "text",
      "heading": "About our sessions",
      "paragraphs": ["Everyone is welcome.", "Please contact us for details."]
    }
  ]
}
```

- Text sections: heading, optional subheading, paragraphs, optional image and optional link.
- Contact sections: name, email, phone, mobile, address, website, opening hours. Use `mailto:` and `tel:` links.
- Timetables: configurable headings and rows, day, start/end or display time, activity and optional description. Make narrow tables scrollable or convert to accessible cards.
- Image/text sections: image path, alt text, caption, heading, paragraphs and optional image placement.
- Admin supports add, edit, duplicate, delete and reorder for sections, rows and paragraphs; switching section type shows the relevant fields.

## 6. Images page type

```json
{
  "eyebrow": "Our collection",
  "title": "Images & inspiration",
  "description": "Photos from our studio.",
  "items": [
    {
      "location": "images/studio.jpg",
      "name": "Our studio",
      "description": "A look inside our creative space.",
      "alt": "Interior of the studio",
      "category": "Facilities"
    }
  ]
}
```

- Render responsive thumbnails with names and descriptions; support configured columns and aspect ratio, lazy loading, and missing-image placeholders.
- Clicking an image opens a full-size modal/lightbox using a native `<dialog>` where supported, with name, description, close button, Escape key, backdrop click, keyboard focus restoration and responsive sizing.
- Admin edits image **references only**: location, name, description, alt text, optional category, order and preview. **No image upload UI**.
- Relative image paths must work under GitHub Pages project URLs.

## 7. News page type

```json
{
  "eyebrow": "News & updates",
  "title": "Latest news",
  "description": "What's happening in our community.",
  "articles": [
    {
      "number": 11,
      "title": "Community update",
      "date": "2026-12-19",
      "heading": "Upcoming events",
      "paragraphs": [
        "Our next community event is approaching.",
        "We look forward to welcoming everyone."
      ]
    },
    {
      "number": 10,
      "title": "Previous update",
      "date": "2026-12-10",
      "heading": "Previous events",
      "paragraphs": ["Thank you to everyone who attended."]
    }
  ]
}
```

- Sort articles by **numeric `number` descending** regardless of JSON array order or date; `11` must appear above `10`.
- Display article number, date, title, heading/subject and each paragraph as a separate paragraph.
- Admin can add, edit, duplicate, delete and reorder paragraphs, and edit article metadata.
- New article defaults to `max(existing article numbers) + 1`; reject duplicate numbers and non-integer values.
- Home's latest-news preview uses the same numeric sorting logic.

## 8. Social media configuration

Support Facebook, Instagram, TikTok, X (Twitter), YouTube, LinkedIn, Pinterest, Threads, Bluesky, WhatsApp and custom platforms.

Each social link has `platform`, `url`, `enabled` and optional `order`. Admin can add, remove, rename, reorder and enable/disable links. Show enabled links in the desktop sidebar and optionally in contact sections. Use accessible labels, validate `http:`/`https:` URLs and apply `target="_blank" rel="noopener noreferrer"`.

## 9. Public website appearance

**Remove the public-facing customisation panel completely.** Visitors see the published appearance defined by `config.json`; there should be no controls to modify themes, colours, layout or fonts on the public site. The public site's JavaScript only **reads and applies** design values using CSS custom properties.

Retain these configuration options:

| Category | Values |
|---|---|
| Themes | Violet, Ocean, Forest, Rose, Sunset, Midnight, Emerald, Ruby, Gold, Teal, Lavender, Slate, Coral, Sky, Lime, Berry, Sand, Ice, Dark Plum, Dark Teal, Dark Ember, Graphite, Coffee, Candy |
| Colours | Primary, secondary, background, cards, main text, muted text, border (optional) |
| Navigation | Sidebar (`side`), top (`top`), compact (`compact`), wide (`wide`) |
| Surface | Soft, flat, raised, outlined, glass, gradient |
| Density | Tight, normal, spacious |
| Typography | System, serif, monospace, Arial, Georgia, Verdana |
| Other | Text scale 80–130%, corner radius 0–40px, hero alignment, transitions on/off |
| Gallery | 2–5 columns; 4/3, 1/1, 3/4, 16/9 image ratios |

Use the exact configuration keys in the example `design` object. The **admin page owns all controls for these values**.

## 10. Admin interface: modern dashboard

Build `admin.html` and `admin.js` as a polished, responsive configuration editor with left navigation and a main workspace.

Sections:

1. **Pages:** page list, order, visibility, add/edit/duplicate/delete and type-specific content forms.
2. **Site details:** branding, title, descriptions, copyright and header labels.
3. **Social media:** platform list, URLs, visibility and order.
4. **Design & colours:** full visual editor described below.
5. **Configuration:** load, validate, preview, download and save JSON.

Use clear field labels, inline validation, confirmation for deletion, accessible controls, visible unsaved-change state and warnings before leaving with edits. Preserve unknown optional fields on round-trip. Never silently discard configuration properties.

### Design & colours editor: match the former public customisation panel

This is a **primary requirement**, not a generic key/value form.

- Display all **24 named theme presets** as clickable visual colour swatches, with selected-state indication.
- Clicking a preset must set the entire associated palette, update the JSON design object and refresh the live preview immediately.
- Provide individual HTML colour pickers for primary accent, secondary accent, page background, card background, main text and muted text, showing the hex value beside each picker. Custom edits set `theme` to `Custom`.
- Provide labelled dropdowns for navigation layout, surface style, spacing density, hero alignment, font, transitions, gallery columns and image aspect ratio.
- Provide sliders for corner radius (0–40px) and text size (80–130%), with current numeric values.
- Include a **live preview panel** showing a miniature hero, navigation, card, button and gradient/visual element. Reflect selected colours, font, spacing, radius, alignment, layout and style without changing the public site's production configuration.
- Preview must update on `input`/`change`, not only after saving.
- Include **Reset design** to restore the design from the last loaded JSON, without resetting page content.
- Provide a way to open a separate preview of the **whole site using unsaved configuration**, without publishing it or modifying production JSON. Use a safe same-origin preview mechanism and avoid exposing edit capabilities in the public site.
- Clearly mark settings not fully represented by the miniature preview and ensure they still apply correctly to the published website.

### Dynamic form behaviour

- String → text input; long text → textarea; boolean → checkbox/toggle; colour → colour picker; date → date input; number → numeric input; enum → dropdown.
- Arrays → add, remove, duplicate, reorder controls. Nested objects → grouped fieldsets.
- Page-target fields → dropdown populated from configured page IDs.
- For articles, suggest next number and validate uniqueness.
- For image references, preview the URL/path and show a missing-image state.
- Preserve form focus where practical; avoid unnecessary full editor rerenders on each keystroke.

## 11. JSON loading, editing, validation and saving

On opening `admin.html`, render the **admin shell immediately**, then fetch `./config.json` with `cache: 'no-store'`. If fetching fails, display a prominent error with the requested URL and HTTP status where available; keep the admin navigation, toolbar and **Open JSON** action usable. Do not leave the page blank.

Implement:

- **Open JSON:** file picker to import and validate a local JSON configuration.
- **Reload:** reload deployed `./config.json` with confirmation if unsaved changes exist.
- **Download JSON:** export the complete current configuration as a formatted `config.json` file.
- **Save JSON:** use the File System Access API where supported to write to a user-selected local file; otherwise download. Distinguish local save from repository publication.
- **Preview:** preview unsaved configuration without changing the deployed site.
- **Reset design:** restore design from last loaded config only.
- **Validation:** show field-level errors and block invalid export/save where appropriate.

Validate required top-level objects, supported page types, unique IDs, integer page orders, page-target references, boolean values, hex colours, design enum values, image references, social URLs, news article integer uniqueness and ISO dates (`YYYY-MM-DD`). Preserve optional unknown fields. Avoid `eval()` and avoid inserting JSON content via `innerHTML`.

If the editor is opened from a `file://` URL, `fetch` may fail. Support manual **Open JSON** rather than pretending local fetch always works.

## 12. GitHub Pages publishing workflow and security

**GitHub Pages cannot write `config.json` back to a GitHub repository.** Default workflow:

1. Open admin editor locally (preferred) or on a published URL.
2. Open the current `config.json` or let it load from the same directory.
3. Edit pages, news, images, socials and design.
4. Validate and preview unsaved changes.
5. Download/save the updated `config.json` locally.
6. Commit and push the file to the GitHub repository, through GitHub's web interface or Git.
7. Wait for GitHub Pages deployment and refresh the public site.

**Security:** A published `admin.html` is publicly accessible and is **not authenticated**. It must not have any implicit ability to change repository contents. Recommend keeping the editor outside the Pages publishing directory or using it locally. If included in the public Pages directory, make clear that anyone can use it to edit and download their own local copy, but cannot publish to the repository.

Do not store GitHub personal access tokens in the browser, JavaScript, HTML, JSON or local storage. A future direct-publish feature would require a separately designed, authenticated workflow with least-privilege permissions, review, validation and auditability; **do not implement an unauthenticated write endpoint**.

## 13. Responsive behaviour and accessibility

- Desktop (>900px): full sidebar or configured top navigation, multi-column hero and gallery.
- Tablet (651–900px): stacked hero, reduced columns, responsive cards.
- Mobile (≤650px): accessible hamburger menu, stacked content, readable forms, responsive images and scrollable tables.
- Hamburger button must use `aria-expanded`, `aria-controls`, accessible name, keyboard support and close after navigation.
- Ensure no page-level horizontal scrolling at 320px width.
- Modal lightbox must support Escape, close button, backdrop interaction and focus restoration.
- Use semantic headings, labels, alt text, visible focus rings, sufficient contrast and reduced-motion preferences.
- Admin sidebar must adapt to small screens; all editing and saving actions must remain accessible on touch devices.

## 14. GitHub Pages deployment documentation

Include a complete `README.md` with:

- Architecture, file structure and config schema.
- Adding, deleting, disabling and ordering pages.
- Editing each page type, news numbering, image references, social links and themes.
- Local admin editing, import/export, unsaved preview and publication workflow.
- Instructions to create a GitHub repository and enable **Settings → Pages → Deploy from a branch → main → /(root)** (or `/docs` if chosen).
- Explanation of user/organisation URLs vs project-site URLs and why all paths must be relative.
- `.nojekyll` purpose and deployment verification.
- Guidance for custom domains and optional secondary IIS deployment.
- How to troubleshoot missing `config.json`, 404 images, broken links, JSON parse errors, browser console errors, caching and deployment failures.
- Security warning about publishing `admin.html` and never committing secrets.

## 15. Testing and acceptance criteria

Perform automated checks where tools permit, and browser tests if a browser environment is available. Do not claim tests that were not run.

Required checks:

1. All delivered files exist and all HTML/JS/CSS files are non-empty.
2. HTML has valid structure, page title and expected DOM containers.
3. JavaScript passes syntax checks and `config.json` parses successfully.
4. Both public and admin pages load their CSS/JS and JSON correctly from root and repository-subpath URLs.
5. Admin shell remains visible on JSON fetch errors; manual Open JSON works.
6. Pages render in ascending `order`; disabled pages disappear; duplicate IDs are rejected.
7. Page add/edit/duplicate/remove/reorder works; all four page types render correctly.
8. Home cards link to configured pages and the highest-numbered news article appears on Home.
9. News articles display highest number first; new article defaults to max+1; duplicate numbers are rejected.
10. Image thumbnails, full-size modal, captions, close/Escape and missing-image fallback work.
11. Information sections, contact links, timetables and social links work.
12. Public website has **no appearance editing controls**.
13. Admin Design & colours has all **24 presets**, individual colour pickers, dropdowns, sliders and live preview.
14. Theme selection updates the in-memory JSON; download/export preserves all settings and content.
15. Save/Open/Reload/Reset and unsaved-change warnings work; no operation falsely claims to publish to GitHub.
16. Mobile hamburger navigation and admin forms work at 320px, 375px, 768px and desktop widths.
17. No console errors or uncaught exceptions during ordinary navigation and editing.
18. ZIP contents and sizes are checked; no empty `admin.html` or other implementation files.

## 16. Final deliverables

Deliver **one ZIP archive** with:

- `index.html`, `admin.html`, `app.js`, `admin.js`, `styles.css`, `admin.css`, `config.json`, `.nojekyll`, `README.md`.
- Example images if possible; otherwise clearly documented placeholder image paths.
- A populated, valid example configuration with Home, Timetable, Contact, Images and News pages and at least two numbered news articles.
- A concise completion summary and explicit test results/limitations.

**Do not stop at a plan. Build and provide the complete, functioning GitHub Pages website and graphical configuration editor.**
