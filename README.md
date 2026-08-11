# elm-chadcn

Reusable Elm implementations of [shadcn/ui](https://ui.shadcn.com/) components.
The components render ordinary Elm `Html` and currently follow the shadcn Base
UI registry with the Nova style.

## Status

This repository is the `mbr/elm-chadcn` Elm package. Component modules live
under `src/ChadCn`; for example, `src/ChadCn/Button.elm` declares
`ChadCn.Button`. There is no parent `ChadCn.elm` module.

## Components

The repository contains:

- Alert and alert dialog
- Attachment, bubble, marker, and message presentation
- Avatar, badge, and breadcrumb
- Button, field, input, input group, select, and textarea
- Card and table
- Command menu, dialog, dropdown menu, tabs, and tooltip
- Icon catalog, shared popup types, sidebar, and spinner
- Higher-level action button, responsive tabs, and toolbar compositions under
  `ChadCn.Extra`

## Use

Install the package from the Elm package registry:

```console
elm install mbr/elm-chadcn
```

Import components through the `ChadCn` namespace:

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

### Upstream relationship

The components preserve the shadcn Base UI DOM structure, accessibility
attributes, variants, sizes, and Nova defaults where those concepts apply.
Their configuration and state APIs are idiomatic Elm rather than direct ports
of the React APIs. `ChadCn.Table` adds typed column projections, and modules
under `ChadCn.Extra` are local compositions rather than upstream primitives.

### Styling

Components emit Tailwind utilities, semantic theme classes, and `cn-*` hooks.
Tailwind must scan the package's `src/ChadCn` directory in addition to the
consumer's sources. The exact path depends on whether the package source is
installed under `ELM_HOME`, supplied by Nix, or vendored locally. For a checkout
of this repository, Tailwind CSS v4 can include it with:

```css
@import "tailwindcss";
@source "../elm-chadcn/src/ChadCn";
```

The repository follows the [shadcn theme convention](https://ui.shadcn.com/docs/theming)
but does not provide concrete theme values. Use the
[shadcn theme creator](https://ui.shadcn.com/create) to generate a palette and
its light and dark token values. A consuming stylesheet must provide the
following configuration:

- Register class-based dark mode with
  `@custom-variant dark (&:is(.dark *));`.
- Under `@theme inline`, map the semantic colors `background`, `foreground`,
  `card`, `card-foreground`, `popover`, `popover-foreground`, `primary`,
  `primary-foreground`, `secondary`, `secondary-foreground`, `muted`,
  `muted-foreground`, `accent`, `accent-foreground`, `destructive`, `border`,
  `input`, `ring`, `sidebar`, `sidebar-foreground`, `sidebar-accent`,
  `sidebar-accent-foreground`, `sidebar-border`, and `sidebar-ring`. Each mapping
  has the form `--color-primary: var(--primary);`.
- Define those source color variables under both `:root` and `.dark`.
- Define `--radius` and expose `--radius-sm` through `--radius-4xl` under
  `@theme inline`, following the shadcn radius scale.
- Define the `--font-heading` Tailwind theme token. Components otherwise inherit
  the consumer's normal font configuration.
- Define `--sidebar-width` and `--sidebar-width-icon` for `ChadCn.Sidebar`.
- Apply the conventional base styles `border-border outline-ring/50` to `*` and
  `bg-background text-foreground` to `body`.

The full conventional shadcn scaffold additionally defines `chart-1` through
`chart-5`, plus `sidebar-primary` and `sidebar-primary-foreground`. Current
ChadCn components do not consume those tokens, but defining them keeps a theme
compatible with the wider shadcn ecosystem.

## Development

Enter the Nix development environment with `direnv allow`, then run all package,
unit, and headless-browser checks with:

```console
./check.sh
```

The checks validate formatting and generated package documentation, run the Elm
unit tests, compile the browser fixture, and compare its interactions with the
checked-in Chromium baseline. Run formatting after the checks pass:

```console
./format.sh
```

`nix build` runs the reproducible package build and non-browser checks used by
CI. CI runs the browser checks from the pinned development environment because
Chromium cannot run reliably inside a Nix build sandbox.

## License

elm-chadcn is distributed under the [MIT license](LICENSE). It incorporates
material from shadcn/ui, Base UI, and Lucide under compatible permissive
licenses; see [the third-party notices](THIRD_PARTY_NOTICES.md).

This is an independent project and is not affiliated with or endorsed by those
projects.
