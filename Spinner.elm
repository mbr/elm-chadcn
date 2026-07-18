module ChadCn.Spinner exposing (Config, new, view, withClass)

{-| Provides a reusable loading indicator intended for extraction into a standalone package.

Ports the shadcn Base UI spinner using the Nova style.

-}

import ChadCn.Icon as Icon
import Html exposing (Html)
import Html.Attributes exposing (attribute)
import Svg.Attributes as SvgAttributes


{-| Describes a spinner and its presentation.
-}
type Config
    = Config (List String)


{-| Creates a loading spinner.
-}
new : Config
new =
    Config []


{-| Adds a CSS class to the spinner.
-}
withClass : String -> Config -> Config
withClass className (Config classes) =
    Config (classes ++ [ className ])


{-| Renders a configured spinner.
-}
view : Config -> Html msg
view (Config classes) =
    Icon.renderWith
        [ attribute "aria-hidden" "false"
        , attribute "aria-label" "Loading"
        , attribute "data-slot" "spinner"
        , attribute "role" "status"
        , SvgAttributes.class (String.join " " ("size-4 animate-spin" :: classes))
        ]
        Icon.Loader2
