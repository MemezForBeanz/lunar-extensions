# Lunar extension registry (template)

This folder is the starting point for **`lunar-extensions`**, the catalogue Lunar's
Extensions tab installs from (docs/extension-marketplace.md in the Lunar repo). Copy
it into a new **public** GitHub repository; it runs entirely on free GitHub features:
Actions builds and signs the index, Pages serves it, Releases serves the packages.

```text
extensions/<id>.json     one entry per extension (authors edit these by pull request)
publishers/<id>.json     { "id", "name", "github": [logins], "official", "verified" }
revoked.json             [{ "id", "versions": [...], "reason" }]: withdrawn versions
tools/ext.lua            runs Lunar's own `ext` commands with plain LuaJIT
.github/workflows/       validate.yml (pull requests), publish.yml (main + nightly)
CODEOWNERS
```

## Setting it up (once)

1. Create the repository from this folder and enable **Pages** with "GitHub Actions"
   as the source.
2. Make two Ed25519 key pairs, **current** and **next**, on a trusted machine:

   ```sh
   openssl genpkey -algorithm ed25519 -out current.pem
   openssl pkey -in current.pem -pubout -outform DER | tail -c 32 | base64   # its public key
   ```

   Keep `next.pem` offline. It's for rotating the key without breaking anyone.
3. Create an environment named **publish** with a required reviewer. Add the secret
   `LUNAR_REGISTRY_SIGNING_KEY` (the whole of `current.pem`) and the variable
   `LUNAR_REGISTRY_PUBLIC_KEY` (its base64 public key).
4. In Lunar, set `index_url` and both public keys in
   `src/lua/core/lib/Marketplace/Policy.lua` (`M.OFFICIAL`) and release it. Until a
   release carries them, users can point Lunar at the registry with the
   `marketplace.index_url` and `marketplace.public_keys` settings.
5. Replace `@OWNER` in CODEOWNERS, and set `LUNAR_REF` in both workflows to the Lunar
   release whose validator you trust.

The index is at `https://<owner>.github.io/<repo>/v1/index.json`, with its signature
next to it as `index.json.sig`.

## How a change is published

`validate.yml` runs on every pull request with no secrets. It downloads each package
from the author's release, checks its SHA-256, and runs `lunar-cli ext check`, which
fails if the code uses something the manifest doesn't declare. Then it builds the
index as a dry run.

After the merge, `publish.yml` runs in the protected environment:
1. It copies every package to a release in this repo (`<id>-<version>`), so authors
   can't change or delete what users download.
2. It builds the index, with the current time as its `sequence`.
3. It signs the exact bytes with OpenSSL.
4. It checks the signature the way Lunar will, then deploys to Pages.

The nightly run re-signs the index, so its 14-day `expires` keeps moving forward. If
the registry stops publishing, clients stop installing (installed extensions keep
working).

## Withdrawing a version

Add it to `revoked.json` and merge. Every Lunar that refreshes turns that version off
before it runs again, and offers the next good version.

## Rotating the key

Ship a Lunar release that trusts **current** and **next** (it already should). Move
the signing secret to `next.pem`, then make a fresh key that becomes the next one in a
later release.
