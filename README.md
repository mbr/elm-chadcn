# elm-chadcn

Reusable Elm implementations of [shadcn/ui](https://ui.shadcn.com/) components.
They render ordinary Elm `Html` and preserve the shadcn Base UI DOM structure,
accessibility attributes, variants, sizes, and Nova defaults where those
concepts apply. Their configuration and state APIs are idiomatic Elm rather
than direct ports of the React APIs.

The package implements a subset of the shadcn component registry rather than a
complete set. To request a missing component, open an issue rather than a pull
request.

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

### Styling

Build one stylesheet for your application with Tailwind CSS 4.3. The package
includes [src/chadcn.css](src/chadcn.css), a Tailwind input with the semantic
token mappings and data variants. No `shadcn` npm package is required.

Copy `src/chadcn.css` from the matching package version into your `css/`
directory, or import it directly from your build environment. Elm installs it
under `$ELM_HOME/0.19.1/packages/mbr/elm-chadcn/<version>/src/` (by default,
`ELM_HOME` is `~/.elm`). Refresh the copy when upgrading.

For `css/input.css`, we recommend scanning the compiled Elm application:

```css
@import "tailwindcss" source(none);
@import "./chadcn.css";
@source "../elm-stuff/app.js";
@source "../public";
```

Build in this order and link `app.css` from your page:

```sh
elm make src/Main.elm --optimize --output=elm-stuff/elm.js
esbuild elm-stuff/elm.js --outfile=elm-stuff/app.js
tailwindcss -i css/input.css -o public/app.css --minify
```

The intermediate `esbuild` pass prints escaped quotes in selectors like
`[&_svg:not([class*='size-'])]:size-4` in a form Tailwind can scan. Scan this
file before minifying the JavaScript. Elm has already removed unreachable code,
so unused components need not contribute utilities. Tailwind still sees all
branches in the remaining code. Keep class names as complete string literals.

Alternatively, skip `esbuild` and replace the `app.js` source with the Elm
sources. Adjust the package path relative to `css/input.css`:

```css
@source "../src";
@source "../vendor/elm-chadcn/src/ChadCn";
```

This scans every component, but lets Tailwind run independently of `elm make`.

### Runtime themes

Apply `Theme.attributes Theme.default` to a single root around your components.
The default uses the neutral palette, follows the system color scheme and
inherits the application's fonts. To customize it:

```elm
import ChadCn.Theme as Theme
import Html exposing (div)


view model =
    let
        base =
            Theme.neutral

        palette =
            { base
                | primary = Theme.Color "#123456" "#aabbcc"
                , primaryForeground = Theme.Color "white" "#101010"
            }

        theme =
            Theme.default
                |> Theme.withMode model.mode
                |> Theme.withPalette palette
                |> Theme.withRadius 0.5
                |> Theme.withFont "Inter, sans-serif"
                |> Theme.withHeadingFont "Georgia, serif"
                |> Theme.withMenuColor Theme.Inverted
                |> Theme.withMenuAccent Theme.Bold
    in
    div (Theme.attributes theme) [ viewContent model ]
```

`Theme.Color` takes light and dark CSS colors, in that order. Use the semantic
pairs from [shadcn/create](https://ui.shadcn.com/create) or your own values.
The radius is in `rem`. The application supplies any web fonts. `Bold` maps the
accent pair to the primary pair throughout the theme. Dropdowns and selects
support `Default`, `Translucent`, `Inverted` and `InvertedTranslucent` surfaces.

Changing `model.mode` between `Theme.Light`, `Theme.Dark` and `Theme.System`,
or changing palette values at runtime, needs no rebuild or ports. The root
uses CSS `light-dark()` and owns the inline `style` attribute. Avoid nesting it
inside another theme or a separate `.dark` wrapper. Only the subtree is styled;
set the page background separately if the root does not fill the viewport.

Existing applications can keep their own [shadcn tokens](https://ui.shadcn.com/docs/theming),
base styles and variants instead of adopting `Theme` and `chadcn.css`.

## Development

Enter the Nix development environment with `direnv allow`, then run all package,
unit, and headless-browser checks with:

```console
./check.sh
```

The checks validate formatting and generated package documentation, run the Elm
unit tests, and compare browser interactions with the checked-in Chromium
baseline. A separate page tests runtime themes against Tailwind CSS generated
from the optimized Elm application. Run formatting after the checks pass:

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
