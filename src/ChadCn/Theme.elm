module ChadCn.Theme exposing
    ( Config, default, attributes
    , Mode(..), withMode
    , Color, Palette, neutral, withPalette
    , withRadius, withFont, withHeadingFont
    , MenuColor(..), MenuAccent(..), withMenuColor, withMenuAccent
    )

{-| Configure a single application root. Import `chadcn.css` in the Tailwind
input so the components consume the inherited variables.

    page =
        Html.div
            (Theme.default
                |> Theme.withMode Theme.System
                |> Theme.withRadius 0.5
                |> Theme.attributes
            )
            [ content ]

@docs Config, default, attributes
@docs Mode, withMode
@docs Color, Palette, neutral, withPalette
@docs withRadius, withFont, withHeadingFont
@docs MenuColor, MenuAccent, withMenuColor, withMenuAccent

-}

import Html exposing (Attribute)
import Html.Attributes exposing (attribute, classList)
import Html.Attributes.Extra exposing (attributeIf)


{-| Appearance inherited by the components inside one root.
-}
type Config
    = Config
        { palette : Palette
        , mode : Mode
        , radius : Float
        , font : String
        , heading : String
        , menuColor : MenuColor
        , menuAccent : MenuAccent
        }


{-| Select an explicit appearance or follow the browser's color preference.
-}
type Mode
    = Light
    | Dark
    | System


{-| Inverted menus use the dark palette even on a light page.
-}
type MenuColor
    = Default
    | Inverted
    | Translucent
    | InvertedTranslucent


{-| Bold replaces the accent pair with the primary pair, as in shadcn/create.
-}
type MenuAccent
    = Subtle
    | Bold


{-| A pair of CSS colors, for example `Color "#043675" "#aaccff"`.
-}
type alias Color =
    { light : String, dark : String }


{-| Semantic shadcn colors. Start with `neutral` and use record updates to
customize individual tokens. Use trusted CSS values, not declarations.
-}
type alias Palette =
    { background : Color
    , foreground : Color
    , card : Color
    , cardForeground : Color
    , popover : Color
    , popoverForeground : Color
    , primary : Color
    , primaryForeground : Color
    , secondary : Color
    , secondaryForeground : Color
    , muted : Color
    , mutedForeground : Color
    , accent : Color
    , accentForeground : Color
    , destructive : Color
    , border : Color
    , input : Color
    , ring : Color
    , chart1 : Color
    , chart2 : Color
    , chart3 : Color
    , chart4 : Color
    , chart5 : Color
    , sidebar : Color
    , sidebarForeground : Color
    , sidebarPrimary : Color
    , sidebarPrimaryForeground : Color
    , sidebarAccent : Color
    , sidebarAccentForeground : Color
    , sidebarBorder : Color
    , sidebarRing : Color
    }


{-| The neutral palette from the shadcn/ui registry.
-}
neutral : Palette
neutral =
    let
        foreground =
            Color "oklch(0.145 0 0)" "oklch(0.985 0 0)"

        surface =
            Color "oklch(1 0 0)" "oklch(0.205 0 0)"

        secondary =
            Color "oklch(0.97 0 0)" "oklch(0.269 0 0)"

        secondaryForeground =
            Color "oklch(0.205 0 0)" "oklch(0.985 0 0)"

        border =
            Color "oklch(0.922 0 0)" "oklch(1 0 0 / 10%)"

        ring =
            Color "oklch(0.708 0 0)" "oklch(0.556 0 0)"
    in
    { background = Color "oklch(1 0 0)" "oklch(0.145 0 0)"
    , foreground = foreground
    , card = surface
    , cardForeground = foreground
    , popover = surface
    , popoverForeground = foreground
    , primary = Color "oklch(0.205 0 0)" "oklch(0.922 0 0)"
    , primaryForeground = Color "oklch(0.985 0 0)" "oklch(0.205 0 0)"
    , secondary = secondary
    , secondaryForeground = secondaryForeground
    , muted = secondary
    , mutedForeground = Color "oklch(0.556 0 0)" "oklch(0.708 0 0)"
    , accent = secondary
    , accentForeground = secondaryForeground
    , destructive = Color "oklch(0.577 0.245 27.325)" "oklch(0.704 0.191 22.216)"
    , border = border
    , input = Color "oklch(0.922 0 0)" "oklch(1 0 0 / 15%)"
    , ring = ring
    , chart1 = Color "oklch(0.87 0 0)" "oklch(0.87 0 0)"
    , chart2 = Color "oklch(0.556 0 0)" "oklch(0.556 0 0)"
    , chart3 = Color "oklch(0.439 0 0)" "oklch(0.439 0 0)"
    , chart4 = Color "oklch(0.371 0 0)" "oklch(0.371 0 0)"
    , chart5 = Color "oklch(0.269 0 0)" "oklch(0.269 0 0)"
    , sidebar = Color "oklch(0.985 0 0)" "oklch(0.205 0 0)"
    , sidebarForeground = foreground
    , sidebarPrimary = Color "oklch(0.205 0 0)" "oklch(0.488 0.243 264.376)"
    , sidebarPrimaryForeground = Color "oklch(0.985 0 0)" "oklch(0.985 0 0)"
    , sidebarAccent = secondary
    , sidebarAccentForeground = secondaryForeground
    , sidebarBorder = border
    , sidebarRing = ring
    }


{-| Neutral colors, inherited fonts and translucent menus.
-}
default : Config
default =
    Config
        { palette = neutral
        , mode = System
        , radius = 0.625
        , font = "inherit"
        , heading = "inherit"
        , menuColor = Translucent
        , menuAccent = Subtle
        }


{-| Choose which half of the palette to display.
-}
withMode : Mode -> Config -> Config
withMode mode (Config config) =
    Config { config | mode = mode }


{-| Replace the semantic color pairs.
-}
withPalette : Palette -> Config -> Config
withPalette palette (Config config) =
    Config { config | palette = palette }


{-| Set the base corner radius in rem.
-}
withRadius : Float -> Config -> Config
withRadius rem (Config config) =
    Config { config | radius = max 0 rem }


{-| Set a CSS font stack. The application supplies any web fonts.
-}
withFont : String -> Config -> Config
withFont font (Config config) =
    Config { config | font = font }


{-| Override the font stack for headings.
-}
withHeadingFont : String -> Config -> Config
withHeadingFont heading (Config config) =
    Config { config | heading = heading }


{-| Set the surface treatment of dropdown and select menus.
-}
withMenuColor : MenuColor -> Config -> Config
withMenuColor color (Config config) =
    Config { config | menuColor = color }


{-| Choose whether accent utilities should use the primary colors.
-}
withMenuAccent : MenuAccent -> Config -> Config
withMenuAccent accent (Config config) =
    Config { config | menuAccent = accent }


{-| Apply to the root containing the components. These attributes own its
`style` attribute. Put additional inline styles on a separate element.
-}
attributes : Config -> List (Attribute msg)
attributes (Config config) =
    let
        mode =
            case config.mode of
                Light ->
                    "light"

                Dark ->
                    "dark"

                System ->
                    "system"

        solid =
            config.menuColor == Default || config.menuColor == Inverted

        inverted =
            config.menuColor == Inverted || config.menuColor == InvertedTranslucent
    in
    [ attribute "data-chadcn" mode
    , classList [ ( "dark", config.mode == Dark ) ]
    , attributeIf solid (attribute "data-chadcn-solid" "")
    , attributeIf inverted (attribute "data-chadcn-inverted" "")
    , attribute "style"
        (String.join ";"
            (declaration "radius" (String.fromFloat config.radius ++ "rem")
                :: declaration "chadcn-font" config.font
                :: declaration "chadcn-heading" config.heading
                :: colors config.menuAccent config.palette
            )
        )
    ]


{-| Elm's `style` helper does not set custom properties. Keep each supplied
value within its own declaration when writing the combined attribute.
-}
declaration : String -> String -> String
declaration name value =
    if String.contains ";" value then
        ""

    else
        "--" ++ name ++ ":" ++ value


{-| Let the browser resolve colors at the point of use, including dark menus
inside a light page and live changes to the system preference.
-}
colors : MenuAccent -> Palette -> List String
colors accent palette =
    let
        token name pair =
            declaration name ("light-dark(" ++ pair.light ++ "," ++ pair.dark ++ ")")

        ( accentColor, accentForeground ) =
            case accent of
                Subtle ->
                    ( palette.accent, palette.accentForeground )

                Bold ->
                    ( palette.primary, palette.primaryForeground )
    in
    [ token "background" palette.background
    , token "foreground" palette.foreground
    , token "card" palette.card
    , token "card-foreground" palette.cardForeground
    , token "popover" palette.popover
    , token "popover-foreground" palette.popoverForeground
    , token "primary" palette.primary
    , token "primary-foreground" palette.primaryForeground
    , token "secondary" palette.secondary
    , token "secondary-foreground" palette.secondaryForeground
    , token "muted" palette.muted
    , token "muted-foreground" palette.mutedForeground
    , token "accent" accentColor
    , token "accent-foreground" accentForeground
    , token "destructive" palette.destructive
    , token "border" palette.border
    , token "input" palette.input
    , token "ring" palette.ring
    , token "chart-1" palette.chart1
    , token "chart-2" palette.chart2
    , token "chart-3" palette.chart3
    , token "chart-4" palette.chart4
    , token "chart-5" palette.chart5
    , token "sidebar" palette.sidebar
    , token "sidebar-foreground" palette.sidebarForeground
    , token "sidebar-primary" palette.sidebarPrimary
    , token "sidebar-primary-foreground" palette.sidebarPrimaryForeground
    , token "sidebar-accent" palette.sidebarAccent
    , token "sidebar-accent-foreground" palette.sidebarAccentForeground
    , token "sidebar-border" palette.sidebarBorder
    , token "sidebar-ring" palette.sidebarRing
    ]
