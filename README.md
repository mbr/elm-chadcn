# elm-chadcn

Reusable Elm implementations of [shadcn/ui](https://ui.shadcn.com/) components.
The components render ordinary Elm `Html` and currently follow the shadcn Base
UI registry with the Nova style.

## Status

This is an interim source distribution for Git subtree consumption. The goal is
to turn it into a standard Elm package and publish it through the official Elm
package registry. Until then, it intentionally has no `elm.json`; Elm
applications cannot install private Git repositories as package dependencies.

The repository root represents the `ChadCn` module directory: `Button.elm`
declares `ChadCn.Button`, `Extra/Toolbar.elm` declares
`ChadCn.Extra.Toolbar`, and so on. Elm does not require a parent `ChadCn.elm`
module.

## Components

The repository contains:

- Alert and alert dialog
- Attachment, bubble, marker, and message presentation
- Avatar, badge, and breadcrumb
- Button, field, input, input group, select, and textarea
- Card and table
- Command menu, dialog, dropdown menu, tabs, and tooltip
- Icon catalog, sidebar, and spinner
- Higher-level action button, responsive tabs, and toolbar compositions under
  `ChadCn.Extra`

## Use

Place the subtree beneath an Elm source directory at a path ending in
`ChadCn`; for example, `src/ChadCn` when `src` is in `source-directories`:

```console
git remote add elm-chadcn git@github.com:mbr/elm-chadcn.git
git subtree add --prefix=src/ChadCn elm-chadcn main --squash
```

The modules depend on `elm/browser`, `elm/core`, `elm/html`, `elm/json`, and
`elm/svg`. Import components through the `ChadCn` namespace:

```elm
import ChadCn.Button as Button
import Html exposing (text)


saveButton =
    Button.new [ text "Save" ]
        |> Button.withVariant Button.Default
        |> Button.withOnClick Save
        |> Button.view
```

Stateless components generally expose `new`, `withX`, and `view`. Stateful
components additionally expose opaque models, messages, update functions, and
subscriptions where needed.

### Styling

Components emit Tailwind utilities, semantic theme classes, and `cn-*` hooks.
Ensure Tailwind scans the subtree; for Tailwind CSS v4, for example:

```css
@import "tailwindcss";
@import "../src/ChadCn/utilities.css";
@source "../src";
```

`utilities.css` supplies shared behavior that cannot be represented by Tailwind
classes alone. The repository does not include semantic theme tokens or
component-layer rules for the `cn-*` hooks; the consuming stylesheet must
provide them.

### Update and contribute

Pull updates using the same prefix and squash mode:

```console
git subtree pull --prefix=src/ChadCn elm-chadcn main --squash
```

Changes committed beneath the prefix can be pushed back with:

```console
git subtree push --prefix=src/ChadCn elm-chadcn main
```

## Development

Validate and format all modules with:

```console
elm-format --validate *.elm Extra/*.elm
elm-format --yes *.elm Extra/*.elm
```

There is currently no standalone build or interaction test harness. Package
metadata and independent checks will be added as part of preparing the library
for publication.

## License

elm-chadcn is distributed under the [MIT license](LICENSE). It incorporates
material from shadcn/ui, Base UI, and Lucide under compatible permissive
licenses; see [the third-party notices](THIRD_PARTY_NOTICES.md).

This is an independent project and is not affiliated with or endorsed by those
projects.
