# Website

This website is built using [Docusaurus](https://docusaurus.io/), a modern static website generator.

### Installation

```
$ npm install
```

### Local Development

```
$ npm run start
```

This command starts a local development server and opens up a browser window. Most changes are reflected live without having to restart the server.

### Build and deploy

Builds and deployments are processed automatically by Netlify from `main`.
### Versions

The site serves one set of docs per major release, plus the docs for unreleased changes on `main`:

- `docs/` is the current docs. It describes `main` and is served under `/next/`, with a banner saying it's unreleased.
- `versioned_docs/version-<version>/` holds a frozen copy of the docs for each release. The latest one, set by `lastVersion` in `docusaurus.config.js`, is served at `/`.

Edit `docs/` when you change the code. Edit a versioned copy only to fix a mistake in that release's docs.

When you release a new major version, snapshot the current docs and make it the default:

```
$ npm run docusaurus docs:version 14.0.0
```

Then, in `docusaurus.config.js`, set `lastVersion` to `'14.0.0'` and add a label for it under `versions`.
