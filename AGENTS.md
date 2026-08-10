# elm-chadcn

## Repository shape

- This repository is the contents of the `ChadCn` Elm module namespace. Root
  files such as `Button.elm` declare modules such as `ChadCn.Button`.
- `Extra/` contains higher-level compositions rather than upstream primitives.
- The source is currently consumed through Git subtree at a path ending in
  `ChadCn`.
- There is intentionally no `elm.json`, package structure, independent build
  harness, or parent `ChadCn.elm` module. Do not add these without an explicit
  request.
- This repository does not include its Tailwind theme or semantic design
  tokens. `utilities.css` provides reusable behavioral utilities; do not imply
  that the repository is independently styled.

## Scope

- Keep components application-independent. Do not introduce consumer branding,
  domain language, routes, data, or application state.
- Pass caller-owned content and behavior through component inputs.
- Preserve the shadcn Base UI DOM structure, accessibility attributes, variants,
  sizes, and Nova defaults unless a deliberate divergence is documented.
- Record the upstream implementation and style when adding a component.
- Keep general compositions that are not upstream primitives under
  `ChadCn.Extra`.

## Elm APIs

- Prefer `Html msg` when a component does not own messages.
- Keep configuration positional when there are at most two required, trivial
  values and no optional values.
- Use an opaque `Config` when a component has optional values or more than two
  configuration values.
- Construct opaque configurations with `new`. Require only the values necessary
  for a valid component and default optional collections to empty.
- Expose pipe-friendly `withX` modifiers with the configuration as the final
  argument.
- Keep component-owned state separate from render configuration. Prefer
  `view : Model -> Config msg -> Html msg` for stateful components.
- Give stateful components an opaque `Msg` and accept a caller-provided
  `Msg -> msg` translator. The parent stores the component model and forwards
  messages without inspecting them.
- Apply internal state transitions before scheduling parent callbacks.

## HTML and styling

- Keep Tailwind class names as complete string literals so Tailwind can discover
  them statically.
- Prefer named utilities and semantic design tokens over arbitrary values.
- Use arbitrary selector variants only when classes cannot be attached directly
  to generated markup.
- Elm combines repeated `class` attributes and enabled `classList` entries; do
  not add a class-joining helper.
- In mixed HTML and SVG modules, alias `Svg.Attributes` and qualify attributes
  that could collide with HTML attributes.
- Preserve `data-slot`, ARIA, keyboard, focus-management, and disabled-state
  behavior when changing markup.

## Licensing

- The project is distributed under the MIT license in `LICENSE`.
- Preserve all notices in `THIRD_PARTY_NOTICES.md` when copying, generating, or
  replacing third-party material.
- `ChadCn.Icon` contains Lucide 0.474.0 SVG geometry covered by the retained ISC
  notice.
- Record the source, version, and license of newly incorporated material.

## Workflow

- Keep changes confined to this repository unless the task explicitly includes
  a consuming application.
- Validate formatting with:

  ```console
  elm-format --validate *.elm Extra/*.elm
  ```

- Run formatting after checks pass:

  ```console
  elm-format --yes *.elm Extra/*.elm
  ```

- Validate builds and interactions through an integration project until a
  standalone harness exists.
- When synchronizing with a consumer, use explicit Git subtree operations and
  verify that only the intended `ChadCn` prefix changed.
