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

Edit the header, syllabus, assignment descriptions, and assignment deadline table
in `index.qmd`.

Edit `data/schedule.yml` for the calendar and full reading citations. Both views
use the same dates, themes, paper links, and discussants, so changes only need to
be made once. `_quarto.yml` loads this file as project metadata.

The other source files control presentation:

- `_quarto.yml`: site navigation, metadata, footer, and build settings.
- `_brand.yml`: color palette, typography, and bundled font definitions.
- `styles.css`: course layout and responsive sizing.
- `schedule.js`: hover, click, and keyboard behavior for the schedule info icon.
- `fonts/`: bundled Atkinson Hyperlegible font files and their license.
- `filters/course.lua`: generates the calendar and Readings section from YAML.
  It contains no course descriptions or reading information.

## Edit the calendar and readings

`data/schedule.yml` contains the calendar bounds and caption, a `meetings` list,
and a `deadlines` list. Each meeting has a date, theme, and readings:

```yaml
- date: "2027-01-22"
  theme: Reasoning and instructional design
  readings:
    - label: Rao et al. 2026
      citation: "Rao et al. (2026): Students’ Statistical Thinking When Using Generative AI: A Descriptive Case Study"
      url: https://doi.org/10.1080/26939169.2025.2596684
      discussant: Student 3
```

`label` is the short calendar link; `citation` is the full link text in Readings.
Optional `resources` use a short `label`, a longer `description`, and a `url`.
Keep student discussants in ascending numerical order within each meeting.
List meetings in chronological order; changing a meeting date moves it to the
corresponding calendar cell and updates its heading in Readings.

Use quoted `YYYY-MM-DD` dates. Dates must be weekdays within the calendar's
`start` and `end` bounds. The filter checks these constraints and generates
Monday–Friday columns with a row for each week. The calendar scrolls horizontally
on narrow screens.

Each deadline has a `date`, `label`, `url` (usually an assignment anchor such as
`"#ai-policy"`), and `time`. When changing deadlines, also update the ordinary
Markdown deadline table in the Assignments section of `index.qmd`.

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

The workflow waits 60 seconds after uploading to allow GitHub's artifact listing
to catch up before deployment. Each run attempt uses a unique artifact name,
so retrying the workflow does not leave duplicate names for deployment to resolve.
