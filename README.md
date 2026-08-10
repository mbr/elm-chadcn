# elm-chadcn

Reusable Elm implementations of [shadcn/ui](https://ui.shadcn.com/) components.
The components render ordinary Elm `Html` and currently follow the shadcn Base
UI registry with the Nova style.

## Status

This repository currently distributes source files for Git subtree consumption.
It is not an Elm package and intentionally has no `elm.json`. Elm applications
cannot install private Git repositories as package dependencies.

The repository root represents the `ChadCn` module directory: `Button.elm`
declares `ChadCn.Button`, `Extra/Toolbar.elm` declares
`ChadCn.Extra.Toolbar`, and so on. Elm does not require a parent `ChadCn.elm`
module.

## Components

The repository contains:

- Alert and alert dialog
- Avatar, badge, and breadcrumb
- Button, field, input, input group, select, and textarea
- Card and table
- Command menu, dialog, dropdown menu, tabs, and tooltip
- Icon catalog, sidebar, and spinner
- Higher-level action button, responsive tabs, and toolbar compositions under
  `ChadCn.Extra`

## Using the subtree

Place the repository at a path matching its module namespace. For an application
with `src` as an Elm source directory:

```console
git subtree add \
  --prefix=src/ChadCn \
  git@github.com:mbr/elm-chadcn.git \
  main \
  --squash
```

Pull later changes with:

```console
git subtree pull \
  --prefix=src/ChadCn \
  git@github.com:mbr/elm-chadcn.git \
  main \
  --squash
```

The modules use only the official `elm/browser`, `elm/html`, `elm/json`, and
`elm/svg` packages in addition to `elm/core`.

## Styling

Components emit Tailwind CSS utility classes, semantic theme classes, and
`cn-*` component hooks. Consumers must ensure Tailwind scans the subtree and
must provide the corresponding semantic tokens and component-layer rules.

## Development

Validate and format all modules with:

```console
elm-format --validate *.elm Extra/*.elm
elm-format --yes *.elm Extra/*.elm
```

There is currently no standalone build or interaction test harness. Package
metadata and independent checks can be added when the library is prepared for
release through the official Elm package registry.

## License

elm-chadcn is distributed under the [MIT license](LICENSE). It incorporates
material from shadcn/ui, Base UI, and Lucide under compatible permissive
licenses; see [the third-party notices](THIRD_PARTY_NOTICES.md).

This is an independent project and is not affiliated with or endorsed by those
projects.
