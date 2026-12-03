# Publishing an extension

1. **Declare what it uses** in `manifest.json`: `permissions` (see Lunar's
   docs/manifest.md), plus `publisher`, `license` and `repository`. A community id is
   `<publisher>.<name>`, for example `example-dev.regex`.
2. **Check and pack it** with Lunar's CLI:

   ```sh
   lunar-cli ext check path/to/extension     # fails on permissions used but not declared
   lunar-cli ext pack  path/to/extension     # writes <id>-<version>.lunarext, prints its entry
   ```

3. **Attach** the `.lunarext` file to a release in your repository (tag e.g. `v0.4.0`).
4. **Open a pull request** here adding or updating `extensions/<id>.json`:

   ```json
   {
     "id": "example-dev.regex",
     "publisher": "example-dev",
     "repository": "https://github.com/example-dev/lunar-regex",
     "categories": ["developer-tools"],
     "versions": [
       { "version": "0.4.0", "tag": "v0.4.0", "asset": "example-dev.regex-0.4.0.lunarext",
         "sha256": "<from lunar-cli ext pack>" }
     ]
   }
   ```

   List versions newest first. Lunar installs the newest one the user's Lunar can
   run. First-time publishers are added to `publishers/` by a maintainer.

## Review

| Change | Who merges |
|---|---|
| A new extension or publisher | A maintainer |
| An update with the same or fewer permissions and no `native` | The publisher, once checks pass |
| An update that adds or widens a permission | A maintainer |
| Any version that declares `native` | A maintainer |

Extensions run with the user's full permissions; Lunar doesn't sandbox them. Users see
the declared permissions before anything loads, so declare honestly. The checks fail
when the code shows signs of something undeclared.
