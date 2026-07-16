module ChadCn.Spinner exposing (Config, new, view, withClass)

{-| Provides a reusable loading indicator intended for extraction into a standalone package.

Ports the shadcn Base UI spinner using the Nova style.

-}

import Html exposing (Html)
import Html.Attributes exposing (attribute)
import Svg exposing (path, svg)
import Svg.Attributes exposing (class, d, fill, stroke, strokeLinecap, strokeLinejoin, strokeWidth, viewBox)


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
    svg
        [ attribute "aria-label" "Loading"
        , attribute "data-slot" "spinner"
        , attribute "role" "status"
        , class (String.join " " ("size-4 animate-spin" :: classes))
        , fill "none"
        , stroke "currentColor"
        , strokeLinecap "round"
        , strokeLinejoin "round"
        , strokeWidth "2"
        , viewBox "0 0 24 24"
        ]
        [ path [ d "M21 12a9 9 0 1 1-6.219-8.56" ] [] ]
