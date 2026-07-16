module ChadCn.Spinner exposing (Config, new, view, withAttributes)

{-| Provides a reusable loading indicator intended for extraction into a standalone package.

Ports the shadcn Base UI spinner using the Nova style.

-}

import Html exposing (Attribute, Html)
import Html.Attributes exposing (attribute, class)
import Svg exposing (path, svg)
import Svg.Attributes exposing (d, fill, stroke, strokeLinecap, strokeLinejoin, strokeWidth, viewBox)


{-| Describes a spinner and its native attributes.
-}
type Config msg
    = Config (List (Attribute msg))


{-| Creates a loading spinner.
-}
new : Config msg
new =
    Config []


{-| Adds native attributes to the spinner.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuredAttributes) =
    Config (configuredAttributes ++ attributes)


{-| Renders a configured spinner.
-}
view : Config msg -> Html msg
view (Config attributes) =
    svg
        ([ attribute "aria-label" "Loading"
         , attribute "data-slot" "spinner"
         , attribute "role" "status"
         , class "size-4 animate-spin"
         , fill "none"
         , stroke "currentColor"
         , strokeLinecap "round"
         , strokeLinejoin "round"
         , strokeWidth "2"
         , viewBox "0 0 24 24"
         ]
            ++ attributes
        )
        [ path [ d "M21 12a9 9 0 1 1-6.219-8.56" ] [] ]
