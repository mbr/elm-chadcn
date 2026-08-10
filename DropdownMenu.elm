module ChadCn.DropdownMenu exposing
    ( Align(..)
    , Config
    , Entry
    , Item
    , ItemVariant(..)
    , Model
    , Msg
    , Side(..)
    , dismiss
    , group
    , init
    , isOpen
    , item
    , label
    , new
    , newItem
    , separator
    , shortcut
    , subscriptions
    , update
    , view
    , withAlign
    , withAlignOffset
    , withContent
    , withContentAttributes
    , withItemAttributes
    , withItemDisabled
    , withItemInset
    , withItemVariant
    , withSide
    , withSideOffset
    )

{-| Provides a shadcn Base UI and Nova-style dropdown menu intended for extraction into a standalone package.
-}

import Browser.Dom as Dom
import Browser.Events
import Html exposing (Attribute, Html, div, span)
import Html.Attributes exposing (attribute, class, id, style, tabindex)
import Html.Events
import Json.Decode as Decode
import Maybe.Extra
import Task


{-| Controls popup alignment along its anchor.
-}
type Align
    = Start
    | Center
    | End


{-| Describes a dropdown menu and its contents.
-}
type Config msg
    = Config
        { align : Align
        , alignOffset : Float
        , content : List (Entry msg)
        , contentAttributes : List (Attribute msg)
        , side : Side
        , sideOffset : Float
        , translate : Msg -> msg
        , trigger : List (Attribute msg) -> Html msg
        }


{-| Describes one dropdown menu content element.
-}
type Entry msg
    = GroupEntry (List (Attribute msg)) (List (Entry msg))
    | ItemEntry (Item msg)
    | LabelEntry (List (Attribute msg)) (List (Html msg))
    | SeparatorEntry (List (Attribute msg))


{-| Describes an interactive dropdown menu item.
-}
type Item msg
    = Item
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , disabled : Bool
        , inset : Bool
        , label : String
        , onSelect : msg
        , variant : ItemVariant
        }


{-| Controls a dropdown menu item's semantic appearance.
-}
type ItemVariant
    = Default
    | Destructive


{-| Holds dropdown menu interaction and positioning state.
-}
type Model
    = Model State


{-| Holds the internal dropdown menu state.
-}
type alias State =
    { anchor : Maybe Dom.Element
    , highlighted : Maybe Int
    , id : String
    , open : Bool
    , popup : Maybe Dom.Element
    }


{-| Describes messages handled by a dropdown menu.
-}
type Msg
    = Dismissed
    | FinishedDomAction
    | Focused Int
    | Hovered Int
    | MeasuredAnchor (Result Dom.Error Dom.Element)
    | MeasuredPopup (Result Dom.Error Dom.Element)
    | PressedMenuKey MenuKey
    | PressedTrigger
    | PressedTriggerKey OpenFocus
    | Resized Int Int
    | Selected Int
    | StoppedPropagation


{-| Controls the preferred side of the popup.
-}
type Side
    = Top
    | Bottom
    | Left
    | Right


{-| Describes an indexed menu item.
-}
type alias IndexedItem msg =
    { index : Int
    , item : Item msg
    }


{-| Describes menu keyboard actions.
-}
type MenuKey
    = Activate
    | CloseForTab
    | CloseWithEscape
    | FocusFirst
    | FocusLast
    | FocusNext
    | FocusPrevious


{-| Controls initial focus when opening a menu.
-}
type OpenFocus
    = FirstItem
    | LastItem


{-| Describes a collision-adjusted popup placement.
-}
type alias Placement =
    { availableHeight : Float
    , left : Float
    , side : Side
    , top : Float
    , transformOrigin : String
    }


{-| Tracks indexes while rendering menu content.
-}
type alias RenderState =
    { groupIndex : Int
    , itemIndex : Int
    }


{-| Carries shared values while rendering menu content.
-}
type alias ViewContext msg =
    { groupLabelId : Maybe String
    , highlighted : Maybe Int
    , menuId : String
    , translate : Msg -> msg
    }


{-| Creates closed dropdown menu state with a stable DOM identifier.
-}
init : String -> Model
init menuId =
    Model
        { anchor = Nothing
        , highlighted = Nothing
        , id = menuId
        , open = False
        , popup = Nothing
        }


{-| Closes the dropdown menu without moving focus.
-}
dismiss : Model -> Model
dismiss =
    close


{-| Returns whether the dropdown menu is open.
-}
isOpen : Model -> Bool
isOpen (Model state) =
    state.open


{-| Creates a dropdown configuration with a composed trigger.
-}
new : (Msg -> msg) -> (List (Attribute msg) -> Html msg) -> Config msg
new translate trigger =
    Config
        { align = Start
        , alignOffset = 0
        , content = []
        , contentAttributes = []
        , side = Bottom
        , sideOffset = 4
        , translate = translate
        , trigger = trigger
        }


{-| Sets the popup's alignment.
-}
withAlign : Align -> Config msg -> Config msg
withAlign align (Config configuration) =
    Config { configuration | align = align }


{-| Offsets the popup along its alignment axis.
-}
withAlignOffset : Float -> Config msg -> Config msg
withAlignOffset offset (Config configuration) =
    Config { configuration | alignOffset = offset }


{-| Sets the popup's content.
-}
withContent : List (Entry msg) -> Config msg -> Config msg
withContent content (Config configuration) =
    Config { configuration | content = content }


{-| Adds attributes to the popup.
-}
withContentAttributes : List (Attribute msg) -> Config msg -> Config msg
withContentAttributes attributes (Config configuration) =
    Config
        { configuration
            | contentAttributes = configuration.contentAttributes ++ attributes
        }


{-| Sets the preferred side of the popup.
-}
withSide : Side -> Config msg -> Config msg
withSide side (Config configuration) =
    Config { configuration | side = side }


{-| Sets the distance between the trigger and popup.
-}
withSideOffset : Float -> Config msg -> Config msg
withSideOffset offset (Config configuration) =
    Config { configuration | sideOffset = offset }


{-| Creates a group of related menu entries.
-}
group : List (Attribute msg) -> List (Entry msg) -> Entry msg
group attributes entries =
    GroupEntry attributes entries


{-| Creates a menu group label.
-}
label : List (Attribute msg) -> List (Html msg) -> Entry msg
label attributes content =
    LabelEntry attributes content


{-| Creates a menu separator.
-}
separator : List (Attribute msg) -> Entry msg
separator attributes =
    SeparatorEntry attributes


{-| Renders a menu shortcut.
-}
shortcut : List (Attribute msg) -> List (Html msg) -> Html msg
shortcut attributes content =
    span
        ([ attribute "data-slot" "dropdown-menu-shortcut"
         , class "cn-dropdown-menu-shortcut text-muted-foreground group-focus/dropdown-menu-item:text-accent-foreground ml-auto text-xs tracking-widest"
         ]
            ++ attributes
        )
        content


{-| Creates an enabled menu item.
-}
newItem : String -> msg -> List (Html msg) -> Item msg
newItem itemLabel onSelect content =
    Item
        { attributes = []
        , content = content
        , disabled = False
        , inset = False
        , label = itemLabel
        , onSelect = onSelect
        , variant = Default
        }


{-| Adds attributes to a menu item.
-}
withItemAttributes : List (Attribute msg) -> Item msg -> Item msg
withItemAttributes attributes (Item configuration) =
    Item { configuration | attributes = configuration.attributes ++ attributes }


{-| Controls whether a menu item accepts interaction.
-}
withItemDisabled : Bool -> Item msg -> Item msg
withItemDisabled disabled (Item configuration) =
    Item { configuration | disabled = disabled }


{-| Controls whether a menu item is inset.
-}
withItemInset : Bool -> Item msg -> Item msg
withItemInset inset (Item configuration) =
    Item { configuration | inset = inset }


{-| Sets a menu item's semantic appearance.
-}
withItemVariant : ItemVariant -> Item msg -> Item msg
withItemVariant variant (Item configuration) =
    Item { configuration | variant = variant }


{-| Adds an item to declarative menu content.
-}
item : Item msg -> Entry msg
item =
    ItemEntry


{-| Applies a dropdown menu message.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update ((Config configuration) as config) message ((Model state) as model) =
    case message of
        Dismissed ->
            ( close model, Cmd.none )

        FinishedDomAction ->
            ( model, Cmd.none )

        Focused index ->
            ( Model { state | highlighted = Just index }, Cmd.none )

        Hovered index ->
            ( Model { state | highlighted = Just index }
            , focus configuration.translate (itemId state.id index)
            )

        MeasuredAnchor result ->
            case result of
                Ok anchor ->
                    if state.open then
                        ( Model { state | anchor = Just anchor }
                        , measurePopup configuration.translate state.id
                        )

                    else
                        ( model, Cmd.none )

                Err _ ->
                    ( close model, Cmd.none )

        MeasuredPopup result ->
            case result of
                Ok popup ->
                    if state.open then
                        ( Model { state | popup = Just popup }, Cmd.none )

                    else
                        ( model, Cmd.none )

                Err _ ->
                    ( close model, Cmd.none )

        PressedMenuKey key ->
            handleMenuKey config key model

        PressedTrigger ->
            if state.open then
                ( close model, Cmd.none )

            else
                openMenu FirstItem config model

        PressedTriggerKey openFocus ->
            openMenu openFocus config model

        Resized _ _ ->
            if state.open then
                ( Model { state | anchor = Nothing, popup = Nothing }
                , measureAnchor configuration.translate state.id
                )

            else
                ( model, Cmd.none )

        Selected index ->
            selectItem config index model

        StoppedPropagation ->
            ( model, Cmd.none )


{-| Subscribes to dismissal and repositioning events while open.
-}
subscriptions : Config msg -> Model -> Sub msg
subscriptions (Config configuration) (Model state) =
    if state.open then
        Sub.batch
            [ Browser.Events.onMouseDown (Decode.succeed (configuration.translate Dismissed))
            , Browser.Events.onResize (\width height -> configuration.translate (Resized width height))
            ]

    else
        Sub.none


{-| Renders a dropdown menu.
-}
view : Model -> Config msg -> Html msg
view (Model state) ((Config configuration) as config) =
    div
        [ attribute "data-slot" "dropdown-menu"
        , class "relative"
        , Html.Events.stopPropagationOn "mousedown"
            (Decode.succeed ( configuration.translate StoppedPropagation, True ))
        ]
        (configuration.trigger (triggerAttributes configuration.translate state)
            :: (if state.open then
                    [ viewPortal state config ]

                else
                    []
               )
        )


{-| Returns attributes supplied to the composed trigger.
-}
triggerAttributes : (Msg -> msg) -> State -> List (Attribute msg)
triggerAttributes translate state =
    [ id (triggerId state.id)
    , attribute "data-slot" "dropdown-menu-trigger"
    , attribute "aria-haspopup" "menu"
    , attribute "aria-expanded" (boolString state.open)
    , attribute "aria-controls" (contentId state.id)
    , Html.Events.onClick (translate PressedTrigger)
    , triggerKeydown translate
    ]
        ++ (if state.open then
                [ attribute "data-open" ""
                , attribute "data-popup-open" ""
                ]

            else
                []
           )


{-| Decodes keyboard commands on the trigger.
-}
triggerKeydown : (Msg -> msg) -> Attribute msg
triggerKeydown translate =
    Html.Events.custom "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    case key of
                        "ArrowDown" ->
                            keyboardEvent (translate (PressedTriggerKey FirstItem)) True

                        "ArrowUp" ->
                            keyboardEvent (translate (PressedTriggerKey LastItem)) True

                        "Enter" ->
                            keyboardEvent (translate (PressedTriggerKey FirstItem)) True

                        " " ->
                            keyboardEvent (translate (PressedTriggerKey FirstItem)) True

                        _ ->
                            Decode.fail "Not a dropdown trigger key"
                )
        )


{-| Renders the portal and positioned popup.
-}
viewPortal : State -> Config msg -> Html msg
viewPortal state ((Config configuration) as config) =
    let
        maybePlacement =
            Maybe.map2 (placement configuration) state.anchor state.popup

        actualSide =
            maybePlacement
                |> Maybe.map .side
                |> Maybe.withDefault configuration.side
    in
    div
        [ attribute "data-slot" "dropdown-menu-portal"
        , class "contents"
        ]
        [ div
            (positionerAttributes configuration state maybePlacement actualSide)
            [ viewPopup state config actualSide ]
        ]


{-| Returns popup positioner attributes.
-}
positionerAttributes :
    { config
        | align : Align
        , alignOffset : Float
        , side : Side
        , sideOffset : Float
    }
    -> State
    -> Maybe Placement
    -> Side
    -> List (Attribute msg)
positionerAttributes configuration state maybePlacement actualSide =
    [ class "isolate z-50 outline-none"
    , attribute "data-open" ""
    , attribute "data-align" (alignName configuration.align)
    , attribute "data-side" (sideName actualSide)
    , style "position" "fixed"
    , style "z-index" "50"
    ]
        ++ (case ( state.anchor, maybePlacement ) of
                ( Just anchor, Just popupPlacement ) ->
                    [ style "left" (pixels popupPlacement.left)
                    , style "top" (pixels popupPlacement.top)
                    , style "--anchor-height" (pixels anchor.element.height)
                    , style "--anchor-width" (pixels anchor.element.width)
                    , style "--available-height" (pixels popupPlacement.availableHeight)
                    , style "--available-width" (pixels anchor.viewport.width)
                    , style "--transform-origin" popupPlacement.transformOrigin
                    ]

                _ ->
                    [ style "left" "0"
                    , style "top" "0"
                    , style "visibility" "hidden"
                    ]
           )


{-| Renders the popup and its entries.
-}
viewPopup : State -> Config msg -> Side -> Html msg
viewPopup state (Config configuration) actualSide =
    let
        ( children, _ ) =
            viewEntries
                { groupLabelId = Nothing
                , highlighted = state.highlighted
                , menuId = state.id
                , translate = configuration.translate
                }
                { groupIndex = 0, itemIndex = 0 }
                configuration.content
    in
    div
        (configuration.contentAttributes
            ++ [ id (contentId state.id)
               , attribute "data-slot" "dropdown-menu-content"
               , attribute "data-open" ""
               , attribute "data-align" (alignName configuration.align)
               , attribute "data-side" (sideName actualSide)
               , attribute "aria-labelledby" (triggerId state.id)
               , attribute "role" "menu"
               , tabindex -1
               , class "cn-dropdown-menu-content ring-foreground/10 bg-popover text-popover-foreground min-w-32 rounded-lg p-1 shadow-md ring-1 duration-100 cn-dropdown-menu-content-logical cn-menu-target cn-menu-translucent animate-none! relative bg-popover/70 before:pointer-events-none before:absolute before:inset-0 before:-z-1 before:rounded-[inherit] before:backdrop-blur-2xl before:backdrop-saturate-150 **:data-[slot$=-item]:focus:bg-foreground/10 **:data-[slot$=-item]:data-highlighted:bg-foreground/10 **:data-[slot$=-separator]:bg-foreground/5 **:data-[slot$=-trigger]:focus:bg-foreground/10 **:data-[slot$=-trigger]:aria-expanded:bg-foreground/10! **:data-[variant=destructive]:focus:bg-foreground/10! **:data-[variant=destructive]:text-accent-foreground! **:data-[variant=destructive]:**:text-accent-foreground! z-50 max-h-(--available-height) w-(--anchor-width) origin-(--transform-origin) overflow-x-hidden overflow-y-auto outline-none"
               , menuKeydown configuration.translate
               ]
        )
        children


{-| Decodes keyboard commands within the popup.
-}
menuKeydown : (Msg -> msg) -> Attribute msg
menuKeydown translate =
    Html.Events.custom "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    case key of
                        "ArrowDown" ->
                            keyboardEvent (translate (PressedMenuKey FocusNext)) True

                        "ArrowUp" ->
                            keyboardEvent (translate (PressedMenuKey FocusPrevious)) True

                        "Home" ->
                            keyboardEvent (translate (PressedMenuKey FocusFirst)) True

                        "End" ->
                            keyboardEvent (translate (PressedMenuKey FocusLast)) True

                        "Enter" ->
                            keyboardEvent (translate (PressedMenuKey Activate)) True

                        " " ->
                            keyboardEvent (translate (PressedMenuKey Activate)) True

                        "Escape" ->
                            keyboardEvent (translate (PressedMenuKey CloseWithEscape)) True

                        "Tab" ->
                            keyboardEvent (translate (PressedMenuKey CloseForTab)) False

                        _ ->
                            Decode.fail "Not a dropdown menu key"
                )
        )


{-| Creates a custom keyboard event result.
-}
keyboardEvent : msg -> Bool -> Decode.Decoder { message : msg, preventDefault : Bool, stopPropagation : Bool }
keyboardEvent message preventDefault =
    Decode.succeed
        { message = message
        , preventDefault = preventDefault
        , stopPropagation = preventDefault
        }


{-| Renders menu entries while assigning stable indexes.
-}
viewEntries : ViewContext msg -> RenderState -> List (Entry msg) -> ( List (Html msg), RenderState )
viewEntries context initialState entries =
    List.foldl
        (\entry ( rendered, renderState ) ->
            let
                ( node, nextState ) =
                    viewEntry context renderState entry
            in
            ( node :: rendered, nextState )
        )
        ( [], initialState )
        entries
        |> Tuple.mapFirst List.reverse


{-| Renders one menu entry.
-}
viewEntry : ViewContext msg -> RenderState -> Entry msg -> ( Html msg, RenderState )
viewEntry context renderState entry =
    case entry of
        GroupEntry attributes entries ->
            let
                groupId =
                    context.menuId ++ "-group-" ++ String.fromInt renderState.groupIndex

                groupLabelId =
                    groupId ++ "-label"

                ( children, nextState ) =
                    viewEntries
                        { context | groupLabelId = Just groupLabelId }
                        { renderState | groupIndex = renderState.groupIndex + 1 }
                        entries

                labelAttributes =
                    if List.any isLabel entries then
                        [ attribute "aria-labelledby" groupLabelId ]

                    else
                        []
            in
            ( div
                (attributes
                    ++ [ id groupId
                       , attribute "data-slot" "dropdown-menu-group"
                       , attribute "role" "group"
                       ]
                    ++ labelAttributes
                )
                children
            , nextState
            )

        ItemEntry menuItem ->
            ( viewItem context renderState.itemIndex menuItem
            , { renderState | itemIndex = renderState.itemIndex + 1 }
            )

        LabelEntry attributes content ->
            ( div
                (attributes
                    ++ [ attribute "data-slot" "dropdown-menu-label"
                       , class "cn-dropdown-menu-label text-muted-foreground px-1.5 py-1 text-xs font-medium data-inset:pl-7"
                       ]
                    ++ (context.groupLabelId
                            |> Maybe.map id
                            |> Maybe.Extra.toList
                       )
                )
                content
            , renderState
            )

        SeparatorEntry attributes ->
            ( div
                (attributes
                    ++ [ attribute "data-slot" "dropdown-menu-separator"
                       , attribute "aria-orientation" "horizontal"
                       , attribute "role" "separator"
                       , class "cn-dropdown-menu-separator bg-border -mx-1 my-1 h-px"
                       ]
                )
                []
            , renderState
            )


{-| Identifies label entries.
-}
isLabel : Entry msg -> Bool
isLabel entry =
    case entry of
        LabelEntry _ _ ->
            True

        _ ->
            False


{-| Renders one interactive menu item.
-}
viewItem : ViewContext msg -> Int -> Item msg -> Html msg
viewItem context index (Item configuration) =
    let
        stateAttributes =
            (if context.highlighted == Just index then
                [ attribute "data-highlighted" "" ]

             else
                []
            )
                ++ (if configuration.disabled then
                        [ attribute "data-disabled" ""
                        , attribute "aria-disabled" "true"
                        ]

                    else
                        [ Html.Events.onClick (context.translate (Selected index))
                        , Html.Events.onFocus (context.translate (Focused index))
                        , Html.Events.onMouseEnter (context.translate (Hovered index))
                        ]
                   )
                ++ (if configuration.inset then
                        [ attribute "data-inset" "" ]

                    else
                        []
                   )
    in
    div
        (configuration.attributes
            ++ [ id (itemId context.menuId index)
               , attribute "data-slot" "dropdown-menu-item"
               , attribute "data-variant" (itemVariantName configuration.variant)
               , attribute "aria-label" configuration.label
               , attribute "role" "menuitem"
               , tabindex -1
               , class "cn-dropdown-menu-item focus:bg-accent focus:text-accent-foreground data-[variant=destructive]:text-destructive data-[variant=destructive]:focus:bg-destructive/10 dark:data-[variant=destructive]:focus:bg-destructive/20 data-[variant=destructive]:focus:text-destructive data-[variant=destructive]:*:[svg]:text-destructive not-data-[variant=destructive]:focus:**:text-accent-foreground gap-1.5 rounded-md px-1.5 py-1 text-sm data-inset:pl-7 [&_svg:not([class*='size-'])]:size-4 group/dropdown-menu-item relative flex cursor-default items-center outline-hidden select-none data-disabled:pointer-events-none data-disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0"
               ]
            ++ stateAttributes
        )
        configuration.content


{-| Applies a keyboard action within the menu.
-}
handleMenuKey : Config msg -> MenuKey -> Model -> ( Model, Cmd msg )
handleMenuKey ((Config configuration) as config) key ((Model state) as model) =
    case key of
        Activate ->
            case state.highlighted of
                Just index ->
                    selectItem config index model

                Nothing ->
                    ( model, Cmd.none )

        CloseForTab ->
            ( close model, Cmd.none )

        CloseWithEscape ->
            ( close model, focus configuration.translate (triggerId state.id) )

        FocusFirst ->
            focusBoundary List.head config model

        FocusLast ->
            focusBoundary (List.reverse >> List.head) config model

        FocusNext ->
            moveFocus False config model

        FocusPrevious ->
            moveFocus True config model


{-| Opens a menu and moves focus to a boundary item.
-}
openMenu : OpenFocus -> Config msg -> Model -> ( Model, Cmd msg )
openMenu openFocus (Config configuration) (Model state) =
    let
        indexes =
            enabledIndexes configuration.content

        highlighted =
            case openFocus of
                FirstItem ->
                    List.head indexes

                LastItem ->
                    indexes |> List.reverse |> List.head

        focusId =
            highlighted
                |> Maybe.map (itemId state.id)
                |> Maybe.withDefault (contentId state.id)
    in
    ( Model
        { state
            | anchor = Nothing
            , highlighted = highlighted
            , open = True
            , popup = Nothing
        }
    , Cmd.batch
        [ measureAnchor configuration.translate state.id
        , focus configuration.translate focusId
        ]
    )


{-| Closes a menu and clears transient state.
-}
close : Model -> Model
close (Model state) =
    Model
        { state
            | anchor = Nothing
            , highlighted = Nothing
            , open = False
            , popup = Nothing
        }


{-| Selects an enabled menu item after closing the menu.
-}
selectItem : Config msg -> Int -> Model -> ( Model, Cmd msg )
selectItem (Config configuration) index ((Model state) as model) =
    indexedItems configuration.content
        |> List.filter (\indexed -> indexed.index == index && not (itemDisabled indexed.item))
        |> List.head
        |> Maybe.map
            (\indexed ->
                ( close model
                , Cmd.batch
                    [ focus configuration.translate (triggerId state.id)
                    , schedule (itemSelection indexed.item)
                    ]
                )
            )
        |> Maybe.withDefault ( model, Cmd.none )


{-| Moves focus to a boundary item.
-}
focusBoundary : (List Int -> Maybe Int) -> Config msg -> Model -> ( Model, Cmd msg )
focusBoundary boundary (Config configuration) ((Model state) as model) =
    case boundary (enabledIndexes configuration.content) of
        Just index ->
            ( Model { state | highlighted = Just index }
            , focus configuration.translate (itemId state.id index)
            )

        Nothing ->
            ( model, Cmd.none )


{-| Moves focus to an adjacent item with wrapping.
-}
moveFocus : Bool -> Config msg -> Model -> ( Model, Cmd msg )
moveFocus backwards (Config configuration) ((Model state) as model) =
    let
        indexes =
            if backwards then
                enabledIndexes configuration.content |> List.reverse

            else
                enabledIndexes configuration.content

        remaining =
            case state.highlighted of
                Just current ->
                    dropThrough current indexes

                Nothing ->
                    indexes

        next =
            List.head (remaining ++ indexes)
    in
    case next of
        Just index ->
            ( Model { state | highlighted = Just index }
            , focus configuration.translate (itemId state.id index)
            )

        Nothing ->
            ( model, Cmd.none )


{-| Drops list values through the first matching value.
-}
dropThrough : a -> List a -> List a
dropThrough target values =
    case values of
        [] ->
            []

        value :: remaining ->
            if value == target then
                remaining

            else
                dropThrough target remaining


{-| Returns indexes of enabled menu items.
-}
enabledIndexes : List (Entry msg) -> List Int
enabledIndexes entries =
    indexedItems entries
        |> List.filter (\indexed -> not (itemDisabled indexed.item))
        |> List.map .index


{-| Assigns traversal indexes to menu items.
-}
indexedItems : List (Entry msg) -> List (IndexedItem msg)
indexedItems entries =
    entries
        |> List.foldl indexEntry ( [], 0 )
        |> Tuple.first
        |> List.reverse


{-| Indexes one menu entry and its descendants.
-}
indexEntry : Entry msg -> ( List (IndexedItem msg), Int ) -> ( List (IndexedItem msg), Int )
indexEntry entry ( items, nextIndex ) =
    case entry of
        GroupEntry _ entries ->
            List.foldl indexEntry ( items, nextIndex ) entries

        ItemEntry menuItem ->
            ( { index = nextIndex, item = menuItem } :: items, nextIndex + 1 )

        LabelEntry _ _ ->
            ( items, nextIndex )

        SeparatorEntry _ ->
            ( items, nextIndex )


{-| Returns whether an item is disabled.
-}
itemDisabled : Item msg -> Bool
itemDisabled (Item configuration) =
    configuration.disabled


{-| Returns the message produced by selecting an item.
-}
itemSelection : Item msg -> msg
itemSelection (Item configuration) =
    configuration.onSelect


{-| Measures the trigger after the menu is rendered.
-}
measureAnchor : (Msg -> msg) -> String -> Cmd msg
measureAnchor translate menuId =
    Dom.getElement (triggerId menuId)
        |> Task.attempt (translate << MeasuredAnchor)


{-| Measures the popup after anchor sizing is applied.
-}
measurePopup : (Msg -> msg) -> String -> Cmd msg
measurePopup translate menuId =
    Dom.getElement (contentId menuId)
        |> Task.attempt (translate << MeasuredPopup)


{-| Focuses an element and reports completion.
-}
focus : (Msg -> msg) -> String -> Cmd msg
focus translate elementId =
    Dom.focus elementId
        |> Task.attempt (always (translate FinishedDomAction))


{-| Routes a message through the Elm runtime.
-}
schedule : msg -> Cmd msg
schedule message =
    Task.succeed message
        |> Task.perform identity


{-| Calculates collision-adjusted popup placement.
-}
placement :
    { config
        | align : Align
        , alignOffset : Float
        , side : Side
        , sideOffset : Float
    }
    -> Dom.Element
    -> Dom.Element
    -> Placement
placement configuration anchor popup =
    let
        anchorBox =
            anchor.element

        anchorLeft =
            anchorBox.x - anchor.viewport.x

        anchorTop =
            anchorBox.y - anchor.viewport.y

        popupHeight =
            popup.element.height

        popupWidth =
            popup.element.width

        actualSide =
            chooseSide configuration.side configuration.sideOffset anchorLeft anchorTop anchor popupWidth popupHeight

        alignedLeft =
            alignedPosition configuration.align configuration.alignOffset anchorLeft anchorBox.width popupWidth

        alignedTop =
            alignedPosition configuration.align configuration.alignOffset anchorTop anchorBox.height popupHeight

        left =
            case actualSide of
                Left ->
                    anchorLeft - popupWidth - configuration.sideOffset

                Right ->
                    anchorLeft + anchorBox.width + configuration.sideOffset

                Top ->
                    clampToViewport popupWidth anchor.viewport.width alignedLeft

                Bottom ->
                    clampToViewport popupWidth anchor.viewport.width alignedLeft

        top =
            case actualSide of
                Top ->
                    anchorTop - popupHeight - configuration.sideOffset

                Bottom ->
                    anchorTop + anchorBox.height + configuration.sideOffset

                Left ->
                    clampToViewport popupHeight anchor.viewport.height alignedTop

                Right ->
                    clampToViewport popupHeight anchor.viewport.height alignedTop
    in
    { availableHeight = max 0 (anchor.viewport.height - top - 5)
    , left = clampToViewport popupWidth anchor.viewport.width left
    , side = actualSide
    , top = clampToViewport popupHeight anchor.viewport.height top
    , transformOrigin = transformOrigin actualSide configuration.align
    }


{-| Chooses the preferred or opposite side according to available space.
-}
chooseSide : Side -> Float -> Float -> Float -> Dom.Element -> Float -> Float -> Side
chooseSide preferred offset anchorLeft anchorTop anchor popupWidth popupHeight =
    let
        leftSpace =
            anchorLeft - offset

        rightSpace =
            anchor.viewport.width - anchorLeft - anchor.element.width - offset

        topSpace =
            anchorTop - offset

        bottomSpace =
            anchor.viewport.height - anchorTop - anchor.element.height - offset
    in
    case preferred of
        Left ->
            if popupWidth <= leftSpace then
                Left

            else if popupWidth <= rightSpace then
                Right

            else if popupHeight <= bottomSpace || bottomSpace >= topSpace then
                Bottom

            else
                Top

        Right ->
            if popupWidth <= rightSpace then
                Right

            else if popupWidth <= leftSpace then
                Left

            else if popupHeight <= bottomSpace || bottomSpace >= topSpace then
                Bottom

            else
                Top

        Top ->
            if popupHeight <= topSpace then
                Top

            else if popupHeight <= bottomSpace then
                Bottom

            else if popupWidth <= rightSpace || rightSpace >= leftSpace then
                Right

            else
                Left

        Bottom ->
            if popupHeight <= bottomSpace then
                Bottom

            else if popupHeight <= topSpace then
                Top

            else if popupWidth <= rightSpace || rightSpace >= leftSpace then
                Right

            else
                Left


{-| Aligns a popup edge with its anchor.
-}
alignedPosition : Align -> Float -> Float -> Float -> Float -> Float
alignedPosition align offset anchorStart anchorSize popupSize =
    case align of
        Start ->
            anchorStart + offset

        Center ->
            anchorStart + (anchorSize - popupSize) / 2 + offset

        End ->
            anchorStart + anchorSize - popupSize + offset


{-| Keeps a popup coordinate inside the viewport.
-}
clampToViewport : Float -> Float -> Float -> Float
clampToViewport popupSize viewportSize coordinate =
    clamp 5 (max 5 (viewportSize - popupSize - 5)) coordinate


{-| Returns the CSS transform origin for a placement.
-}
transformOrigin : Side -> Align -> String
transformOrigin side align =
    case side of
        Top ->
            horizontalOrigin align ++ " bottom"

        Bottom ->
            horizontalOrigin align ++ " top"

        Left ->
            "right " ++ verticalOrigin align

        Right ->
            "left " ++ verticalOrigin align


{-| Returns the horizontal transform origin for an alignment.
-}
horizontalOrigin : Align -> String
horizontalOrigin align =
    case align of
        Start ->
            "left"

        Center ->
            "center"

        End ->
            "right"


{-| Returns the vertical transform origin for an alignment.
-}
verticalOrigin : Align -> String
verticalOrigin align =
    case align of
        Start ->
            "top"

        Center ->
            "center"

        End ->
            "bottom"


{-| Returns an alignment's DOM value.
-}
alignName : Align -> String
alignName align =
    case align of
        Start ->
            "start"

        Center ->
            "center"

        End ->
            "end"


{-| Returns a side's DOM value.
-}
sideName : Side -> String
sideName side =
    case side of
        Top ->
            "top"

        Bottom ->
            "bottom"

        Left ->
            "left"

        Right ->
            "right"


{-| Returns an item variant's DOM value.
-}
itemVariantName : ItemVariant -> String
itemVariantName variant =
    case variant of
        Default ->
            "default"

        Destructive ->
            "destructive"


{-| Returns a boolean's ARIA value.
-}
boolString : Bool -> String
boolString value =
    if value then
        "true"

    else
        "false"


{-| Formats a CSS pixel value.
-}
pixels : Float -> String
pixels value =
    String.fromFloat value ++ "px"


{-| Returns the trigger DOM identifier.
-}
triggerId : String -> String
triggerId menuId =
    menuId ++ "-trigger"


{-| Returns the content DOM identifier.
-}
contentId : String -> String
contentId menuId =
    menuId ++ "-content"


{-| Returns a menu item DOM identifier.
-}
itemId : String -> Int -> String
itemId menuId index =
    menuId ++ "-item-" ++ String.fromInt index
