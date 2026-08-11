module ChadCn.Spinner exposing (Config, new, withAttributes, withClass, view)

{-| Provides a loading indicator.

The implementation follows the shadcn Base UI structure and Nova defaults.

@docs Config, new, withAttributes, withClass, view

-}

import ChadCn.Icon as Icon
import Html exposing (Attribute, Html)
import Html.Attributes exposing (attribute)
import Svg.Attributes as SvgAttributes


{-| Describes a spinner and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , classes : List String
        }


{-| Creates a loading spinner.
-}
new : Config msg
new =
    Config
        { attributes = []
        , classes = []
        }


{-| Adds a CSS class to the spinner.
-}
withClass : String -> Config msg -> Config msg
withClass className (Config configuration) =
    Config { configuration | classes = configuration.classes ++ [ className ] }


{-| Adds native attributes to the spinner.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Renders a configured spinner.
-}
view : Config msg -> Html msg
view (Config configuration) =
    Icon.renderWith
        ([ attribute "aria-label" "Loading"
         , attribute "data-slot" "spinner"
         , attribute "role" "status"
         , SvgAttributes.class (String.join " " ("size-4 animate-spin" :: configuration.classes))
         ]
            ++ configuration.attributes
        )
        Icon.Loader2
