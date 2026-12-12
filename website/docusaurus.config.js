// @ts-check
// `@type` JSDoc annotations allow editor autocompletion and type checking
// (when paired with `@ts-check`).
// There are various equivalent ways to declare your Docusaurus config.
// See: https://docusaurus.io/docs/api/docusaurus-config

import {themes as prismThemes} from 'prism-react-renderer';


/** @type {import('@docusaurus/types').Config} */
const config = {
  title: 'Apex FP',
  tagline: 'Functional programming for Salesforce Apex',
  url: 'https://www.apexfp.org',
  baseUrl: '/',
  onBrokenLinks: 'throw',
  favicon: 'img/favicon.ico',
  markdown: {
    hooks: {
      onBrokenMarkdownLinks: 'warn',
    },
  },
  organizationName: 'apex-fp', // Usually your GitHub org/user name.
  projectName: 'apex-fp', // Usually your repo name.
  
  // Even if you don't use internationalization, you can use this field to set
  // useful metadata like html lang. For example, if your site is Chinese, you
  // may want to replace "en" with "zh-Hans".
  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },

  presets: [
    [
      'classic',
      /** @type {import('@docusaurus/preset-classic').Options} */
      ({
        docs: {
          sidebarPath: require.resolve('./sidebars.js'),
          routeBasePath: '/',
          // The latest release is the default at /. Unreleased changes on main are served under /next/.
          // When a new major version is released, snapshot its docs with
          // `npm run docusaurus docs:version <version>` (see README.md) and point lastVersion at it.
          lastVersion: '13.0.0',
          versions: {
            current: {
              label: 'Next (unreleased)',
              path: 'next',
              banner: 'unreleased',
            },
            '13.0.0': {
              label: '13.0.0 (Anne Carson)',
            },
          },
        },
        theme: {
          customCss: './src/css/custom.css',
        },
      }),
    ],
  ],

  themeConfig:
    /** @type {import('@docusaurus/preset-classic').ThemeConfig} */
    ({
      navbar: {
        title: 'Apex FP',
        logo: {
          alt: 'Apex FP Logo',
          src: 'img/logo.svg',
        },
        items: [
          // {
          //   type: 'doc',
          //   docId: 'getting-started',
          //   position: 'left',
          //   label: 'Docs',
          // },
          // {to: '/blog', label: 'Blog', position: 'left'},
          {
            type: 'docsVersionDropdown',
            position: 'right',
          },
          {
            href: 'https://github.com/ipavlic/apex-fp',
            className: 'header-github-link',
            label: 'GitHub',
            position: 'right',
          },
        ],
      },
      prism: {
        theme: prismThemes.github,
        darkTheme: prismThemes.dracula,
        additionalLanguages: ['apex'],
        defaultLanguage: 'apex'
      },
      algolia: {
        appId: 'BH4D9OD16A',
        apiKey: '74336c94033d588be178a3757c5bc716',
        indexName: 'apexfp',
        contextualSearch: false
      }
    }),
};

module.exports = config;
