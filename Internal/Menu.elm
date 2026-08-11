module ChadCn.Internal.Menu exposing
    ( Direction(..)
    , Key(..)
    , keydown
    , move
    , triggerKeydown
    )

{-| Provides shared menu keyboard behavior.
-}

import Html exposing (Attribute)
import Html.Events
import Json.Decode as Decode


{-| Controls traversal order through menu items.
-}
type Direction
    = Forward
    | Backward


{-| Describes keyboard actions within an open menu.
-}
type Key
    = Activate
    | CloseForTab
    | CloseWithEscape
    | FocusFirst
    | FocusLast
    | FocusNext
    | FocusPrevious


{-| Decodes keyboard actions within an open menu.
-}
keydown : String -> (Key -> msg) -> Attribute msg
keydown failureMessage translate =
    Html.Events.custom "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    case key of
                        "ArrowDown" ->
                            keyboardEvent (translate FocusNext) True

                        "ArrowUp" ->
                            keyboardEvent (translate FocusPrevious) True

                        "Home" ->
                            keyboardEvent (translate FocusFirst) True

                        "End" ->
                            keyboardEvent (translate FocusLast) True

                        "Enter" ->
                            keyboardEvent (translate Activate) True

                        " " ->
                            keyboardEvent (translate Activate) True

                        "Escape" ->
                            keyboardEvent (translate CloseWithEscape) True

                        "Tab" ->
                            keyboardEvent (translate CloseForTab) False

                        _ ->
                            Decode.fail failureMessage
                )
        )


{-| Decodes keyboard actions that open a menu.
-}
triggerKeydown : String -> { first : msg, last : msg } -> Attribute msg
triggerKeydown failureMessage messages =
    Html.Events.custom "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    case key of
                        "ArrowDown" ->
                            keyboardEvent messages.first True

                        "ArrowUp" ->
                            keyboardEvent messages.last True

                        "Enter" ->
                            keyboardEvent messages.first True

                        " " ->
                            keyboardEvent messages.first True

                        _ ->
                            Decode.fail failureMessage
                )
        )


{-| Finds an adjacent item with wrapping.
-}
move : Direction -> Maybe comparable -> List comparable -> Maybe comparable
move direction current values =
    let
        ordered =
            case direction of
                Forward ->
                    values

                Backward ->
                    List.reverse values

        remaining =
            case current of
                Just value ->
                    dropThrough value ordered

                Nothing ->
                    ordered
    in
    List.head (remaining ++ ordered)


{-| Drops values through the first matching value.
-}
dropThrough : comparable -> List comparable -> List comparable
dropThrough target values =
    case values of
        [] ->
            []

        value :: remaining ->
            if value == target then
                remaining

            else
                dropThrough target remaining


{-| Creates a custom keyboard event result.
-}
keyboardEvent : msg -> Bool -> Decode.Decoder { message : msg, preventDefault : Bool, stopPropagation : Bool }
keyboardEvent message preventDefault =
    Decode.succeed
        { message = message
        , preventDefault = preventDefault
        , stopPropagation = preventDefault
        }
