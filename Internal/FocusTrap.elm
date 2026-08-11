module ChadCn.Internal.FocusTrap exposing
    ( focus
    , onEscape
    , sentinel
    )

{-| Provides shared modal focus-loop mechanics.
-}

import Browser.Dom as Dom
import Browser.Events
import Html exposing (Html, span)
import Html.Attributes exposing (class, tabindex)
import Html.Events
import Json.Decode as Decode
import Task


{-| Focuses an element and reports completion.
-}
focus : msg -> String -> Cmd msg
focus finished elementId =
    Dom.focus elementId
        |> Task.attempt (always finished)


{-| Subscribes to Escape key presses.
-}
onEscape : msg -> Sub msg
onEscape message =
    Browser.Events.onKeyDown
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    if key == "Escape" then
                        Decode.succeed message

                    else
                        Decode.fail "Not a focus trap dismissal key"
                )
        )


{-| Renders an invisible focus-loop boundary.
-}
sentinel : msg -> Html msg
sentinel message =
    span
        [ class "fixed size-px overflow-hidden opacity-0"
        , tabindex 0
        , Html.Events.onFocus message
        ]
        []
