# STA 790 · Spring 2027

Course website for **STA 790: Teaching Statistics and Data Science in the Age of AI: Content, Pedagogy, and Practice**.
Built with Quarto, following the sidebar and schedule-first structure of
[STA 199](https://sta199-s27.github.io/).

## Preview and render

Install [Quarto](https://quarto.org/docs/get-started/), then run:

```sh
quarto preview
```

To build the static site into `_site/`:

```sh
quarto render
```

Quarto is the only build dependency.

## Edit the course

**All course content is ordinary Markdown in `index.qmd`:** the header, calendar
entries, readings, discussants, assignment descriptions, and deadline table.
Paper URLs are defined once as reference links at the bottom of the document and
shared by the calendar and full reading citations.

The other source files control presentation:

- `_quarto.yml`: site navigation, metadata, footer, and build settings.
- `_brand.yml`: color palette, typography, and bundled font definitions.
- `styles.css`: course layout and responsive sizing.
- `fonts/`: bundled Atkinson Hyperlegible font files and their license.
- `filters/course.lua`: a small layout filter that arranges dated Markdown blocks
  into calendar rows. It contains no course descriptions or reading information.

## Edit the calendar

The calendar is a collection of dated Markdown blocks inside the
`.course-calendar` block in `index.qmd`. For example:

```markdown
::: {.calendar-event date="2027-01-22"}
**Reasoning and instructional design**

- [Rao et al. 2026][rao-et-al-2026]
  [Discussant: Student 3]{.reading-discussant}
:::
```

Edit the text like any other Markdown. Changing the `date` moves the entry to
that calendar cell. Dates must use `YYYY-MM-DD` and fall on a weekday within the
calendar's `start` and `end` dates. The filter generates Monday–Friday columns
and a row for each week, including partial weeks at each end. The calendar
scrolls horizontally on narrow screens.

Deadline entries use the additional `.deadline-event` class. Their link points
to the corresponding assignment heading. Edit deadline dates in both the dated
calendar entry and the assignment deadline table. If you change a discussant or
move a paper, update its calendar entry and its full entry in the Readings section.
Keep student discussants in ascending numerical order within each meeting.

## Colors

The accent is a screen approximation of **PANTONE 14-4812 Aqua Splash**
(`#85CED1`), [Pantone's 2027 Color of the Year](https://www.pantone.com/color-of-the-year/2027).
Dark teal text and pale aqua surfaces complement the accent.

## Publish

The included GitHub Actions workflow renders the website into `_site/` and
publishes that directory on pushes to `main`. The generated `_site/` folder is
intentionally ignored by Git.

1. Open the repository's [Pages settings](https://github.com/sta790-1-s27/sta790-1-s27.github.io/settings/pages).
2. Under **Build and deployment → Source**, select **GitHub Actions**.
3. Open [Publish course website](https://github.com/sta790-1-s27/sta790-1-s27.github.io/actions/workflows/publish.yml)
   and select **Run workflow**, or push a commit to `main`.

If the live site displays this README, check the Pages source setting. With
**Deploy from a branch** enabled, GitHub's automatic Jekyll deployment can run
alongside the Quarto workflow and overwrite its output. The publishing workflow
checks for this configuration and stops with a specific error when it is found.
Keep `_quarto.yml`'s `output-dir` and the workflow's artifact `path` in sync.
