module ChadCn.Internal.Menu exposing
    ( Direction(..)
    , Entry(..)
    , IndexedEntry(..)
    , ItemWithIndex
    , Key(..)
    , index
    , items
    , keydown
    , move
    , triggerKeydown
    )

{-| Provides shared menu keyboard behavior.
-}

import Html exposing (Attribute, Html)
import Html.Events
import Json.Decode as Decode


{-| Controls traversal order through menu items.
-}
type Direction
    = Forward
    | Backward


{-| Describes declarative menu content.
-}
type Entry item msg
    = Group (List (Attribute msg)) (List (Entry item msg))
    | Item item
    | Label (List (Attribute msg)) (List (Html msg))
    | Separator (List (Attribute msg))


{-| Describes menu content with stable group and item indexes.
-}
type IndexedEntry item msg
    = IndexedGroup Int (List (Attribute msg)) (List (IndexedEntry item msg))
    | IndexedItem Int item
    | IndexedLabel (List (Attribute msg)) (List (Html msg))
    | IndexedSeparator (List (Attribute msg))


{-| Associates a menu item with its traversal index.
-}
type alias ItemWithIndex item =
    { index : Int
    , item : item
    }


{-| Tracks indexes while annotating menu content.
-}
type alias IndexState =
    { group : Int
    , item : Int
    }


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


{-| Assigns stable indexes to groups and interactive items.
-}
index : List (Entry item msg) -> List (IndexedEntry item msg)
index entries =
    indexEntries { group = 0, item = 0 } entries |> Tuple.first


{-| Collects interactive items from indexed menu content.
-}
items : List (IndexedEntry item msg) -> List (ItemWithIndex item)
items entries =
    List.concatMap
        (\entry ->
            case entry of
                IndexedGroup _ _ children ->
                    items children

                IndexedItem itemIndex item ->
                    [ { index = itemIndex, item = item } ]

                IndexedLabel _ _ ->
                    []

                IndexedSeparator _ ->
                    []
        )
        entries


{-| Indexes menu entries from an existing traversal state.
-}
indexEntries : IndexState -> List (Entry item msg) -> ( List (IndexedEntry item msg), IndexState )
indexEntries initialState entries =
    List.foldl
        (\entry ( indexed, state ) ->
            let
                ( indexedEntry, nextState ) =
                    indexEntry state entry
            in
            ( indexedEntry :: indexed, nextState )
        )
        ( [], initialState )
        entries
        |> Tuple.mapFirst List.reverse


{-| Indexes one menu entry and its descendants.
-}
indexEntry : IndexState -> Entry item msg -> ( IndexedEntry item msg, IndexState )
indexEntry state entry =
    case entry of
        Group attributes children ->
            let
                ( indexedChildren, nextState ) =
                    indexEntries
                        { state | group = state.group + 1 }
                        children
            in
            ( IndexedGroup state.group attributes indexedChildren, nextState )

        Item item ->
            ( IndexedItem state.item item
            , { state | item = state.item + 1 }
            )

        Label attributes content ->
            ( IndexedLabel attributes content, state )

        Separator attributes ->
            ( IndexedSeparator attributes, state )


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
