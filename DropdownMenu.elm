module ChadCn.DropdownMenu exposing
    ( Config
    , Entry
    , Item
    , ItemVariant(..)
    , Model
    , Msg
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
import ChadCn.Internal.Menu as Menu
import ChadCn.Popup as Popup
import Extras.String
import Html exposing (Attribute, Html, div, span)
import Html.Attributes exposing (attribute, class, id, tabindex)
import Html.Attributes.Extra
import Html.Events
import Html.Extra
import Json.Decode as Decode
import List.Extra
import Maybe.Extra
import Task


{-| Describes a dropdown menu and its contents.
-}
type Config msg
    = Config
        { align : Popup.Align
        , alignOffset : Float
        , content : List (Entry msg)
        , contentAttributes : List (Attribute msg)
        , side : Popup.Side
        , sideOffset : Float
        , translate : Msg -> msg
        , trigger : List (Attribute msg) -> Html msg
        }


{-| Describes one dropdown menu content element.
-}
type alias Entry msg =
    Menu.Entry (Item msg) msg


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
    | PressedMenuKey Menu.Key
    | PressedTrigger
    | PressedTriggerKey OpenFocus
    | Resized Int Int
    | Selected Int
    | StoppedPropagation


{-| Controls initial focus when opening a menu.
-}
type OpenFocus
    = FirstItem
    | LastItem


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
        { align = Popup.Start
        , alignOffset = 0
        , content = []
        , contentAttributes = []
        , side = Popup.Bottom
        , sideOffset = 4
        , translate = translate
        , trigger = trigger
        }


{-| Sets the popup's alignment.
-}
withAlign : Popup.Align -> Config msg -> Config msg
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
withSide : Popup.Side -> Config msg -> Config msg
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
group =
    Menu.Group


{-| Creates a menu group label.
-}
label : List (Attribute msg) -> List (Html msg) -> Entry msg
label =
    Menu.Label


{-| Creates a menu separator.
-}
separator : List (Attribute msg) -> Entry msg
separator =
    Menu.Separator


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
    Menu.Item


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
        [ configuration.trigger (triggerAttributes configuration.translate state)
        , Html.Extra.viewIf state.open (viewPortal state config)
        ]


{-| Returns attributes supplied to the composed trigger.
-}
triggerAttributes : (Msg -> msg) -> State -> List (Attribute msg)
triggerAttributes translate state =
    [ id (triggerId state.id)
    , attribute "data-slot" "dropdown-menu-trigger"
    , attribute "aria-haspopup" "menu"
    , attribute "aria-expanded" (Extras.String.fromBoolLowercase state.open)
    , attribute "aria-controls" (contentId state.id)
    , Html.Events.onClick (translate PressedTrigger)
    , Menu.triggerKeydown "Not a dropdown trigger key"
        { first = translate (PressedTriggerKey FirstItem)
        , last = translate (PressedTriggerKey LastItem)
        }
    , Html.Attributes.Extra.attributeIf state.open
        (attribute "data-open" "")
    , Html.Attributes.Extra.attributeIf state.open
        (attribute "data-popup-open" "")
    ]


{-| Renders the portal and positioned popup.
-}
viewPortal : State -> Config msg -> Html msg
viewPortal state ((Config configuration) as config) =
    let
        popupConfiguration =
            popupConfig configuration

        maybePlacement =
            Maybe.map2 (Popup.placement popupConfiguration) state.anchor state.popup

        actualSide =
            Popup.actualSide popupConfiguration maybePlacement
    in
    div
        [ attribute "data-slot" "dropdown-menu-portal"
        , class "contents"
        ]
        [ div
            (Popup.positionerAttributes popupConfiguration state.anchor maybePlacement)
            [ viewPopup state config actualSide ]
        ]


{-| Returns shared popup positioning configuration.
-}
popupConfig :
    { config
        | align : Popup.Align
        , alignOffset : Float
        , side : Popup.Side
        , sideOffset : Float
    }
    -> Popup.Config
popupConfig configuration =
    { align = configuration.align
    , alignOffset = configuration.alignOffset
    , side = configuration.side
    , sideOffset = configuration.sideOffset
    }


{-| Renders the popup and its entries.
-}
viewPopup : State -> Config msg -> Popup.Side -> Html msg
viewPopup state (Config configuration) actualSide =
    let
        children =
            configuration.content
                |> Menu.index
                |> viewEntries
                    { groupLabelId = Nothing
                    , highlighted = state.highlighted
                    , menuId = state.id
                    , translate = configuration.translate
                    }
    in
    div
        (configuration.contentAttributes
            ++ [ id (contentId state.id)
               , attribute "data-slot" "dropdown-menu-content"
               , attribute "data-open" ""
               , attribute "data-align" (Popup.alignName configuration.align)
               , attribute "data-side" (Popup.sideName actualSide)
               , attribute "aria-labelledby" (triggerId state.id)
               , attribute "role" "menu"
               , tabindex -1
               , class "cn-dropdown-menu-content ring-foreground/10 bg-popover text-popover-foreground min-w-32 rounded-lg p-1 shadow-md ring-1 duration-100 cn-dropdown-menu-content-logical cn-menu-target cn-menu-translucent animate-none! relative bg-popover/70 before:pointer-events-none before:absolute before:inset-0 before:-z-1 before:rounded-[inherit] before:backdrop-blur-2xl before:backdrop-saturate-150 **:data-[slot$=-item]:focus:bg-foreground/10 **:data-[slot$=-item]:data-highlighted:bg-foreground/10 **:data-[slot$=-separator]:bg-foreground/5 **:data-[slot$=-trigger]:focus:bg-foreground/10 **:data-[slot$=-trigger]:aria-expanded:bg-foreground/10! **:data-[variant=destructive]:focus:bg-foreground/10! **:data-[variant=destructive]:text-accent-foreground! **:data-[variant=destructive]:**:text-accent-foreground! z-50 max-h-(--available-height) w-(--anchor-width) origin-(--transform-origin) overflow-x-hidden overflow-y-auto outline-none"
               , Menu.keydown "Not a dropdown menu key"
                    (configuration.translate << PressedMenuKey)
               ]
        )
        children


{-| Renders indexed menu entries.
-}
viewEntries : ViewContext msg -> List (Menu.IndexedEntry (Item msg) msg) -> List (Html msg)
viewEntries context entries =
    List.map (viewEntry context) entries


{-| Renders one indexed menu entry.
-}
viewEntry : ViewContext msg -> Menu.IndexedEntry (Item msg) msg -> Html msg
viewEntry context entry =
    case entry of
        Menu.IndexedGroup groupIndex attributes entries ->
            let
                groupId =
                    context.menuId ++ "-group-" ++ String.fromInt groupIndex

                groupLabelId =
                    groupId ++ "-label"
            in
            div
                (attributes
                    ++ [ id groupId
                       , attribute "data-slot" "dropdown-menu-group"
                       , attribute "role" "group"
                       , Html.Attributes.Extra.attributeIf (List.any isLabel entries)
                            (attribute "aria-labelledby" groupLabelId)
                       ]
                )
                (viewEntries { context | groupLabelId = Just groupLabelId } entries)

        Menu.IndexedItem itemIndex menuItem ->
            viewItem context itemIndex menuItem

        Menu.IndexedLabel attributes content ->
            div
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

        Menu.IndexedSeparator attributes ->
            div
                (attributes
                    ++ [ attribute "data-slot" "dropdown-menu-separator"
                       , attribute "aria-orientation" "horizontal"
                       , attribute "role" "separator"
                       , class "cn-dropdown-menu-separator bg-border -mx-1 my-1 h-px"
                       ]
                )
                []


{-| Identifies indexed label entries.
-}
isLabel : Menu.IndexedEntry item msg -> Bool
isLabel entry =
    case entry of
        Menu.IndexedLabel _ _ ->
            True

        _ ->
            False


{-| Renders one interactive menu item.
-}
viewItem : ViewContext msg -> Int -> Item msg -> Html msg
viewItem context index (Item configuration) =
    let
        stateAttributes =
            [ Html.Attributes.Extra.attributeIf (context.highlighted == Just index)
                (attribute "data-highlighted" "")
            ]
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
                ++ [ Html.Attributes.Extra.attributeIf configuration.inset
                        (attribute "data-inset" "")
                   ]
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
handleMenuKey : Config msg -> Menu.Key -> Model -> ( Model, Cmd msg )
handleMenuKey ((Config configuration) as config) key ((Model state) as model) =
    case key of
        Menu.Activate ->
            case state.highlighted of
                Just index ->
                    selectItem config index model

                Nothing ->
                    ( model, Cmd.none )

        Menu.CloseForTab ->
            ( close model, Cmd.none )

        Menu.CloseWithEscape ->
            ( close model, focus configuration.translate (triggerId state.id) )

        Menu.FocusFirst ->
            focusBoundary List.head config model

        Menu.FocusLast ->
            focusBoundary List.Extra.last config model

        Menu.FocusNext ->
            moveFocus Menu.Forward config model

        Menu.FocusPrevious ->
            moveFocus Menu.Backward config model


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
                    List.Extra.last indexes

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
        |> List.Extra.find
            (\indexed -> indexed.index == index && not (itemDisabled indexed.item))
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
moveFocus : Menu.Direction -> Config msg -> Model -> ( Model, Cmd msg )
moveFocus direction (Config configuration) ((Model state) as model) =
    case Menu.move direction state.highlighted (enabledIndexes configuration.content) of
        Just index ->
            ( Model { state | highlighted = Just index }
            , focus configuration.translate (itemId state.id index)
            )

        Nothing ->
            ( model, Cmd.none )


{-| Returns indexes of enabled menu items.
-}
enabledIndexes : List (Entry msg) -> List Int
enabledIndexes entries =
    indexedItems entries
        |> List.filter (\indexed -> not (itemDisabled indexed.item))
        |> List.map .index


{-| Assigns traversal indexes to menu items.
-}
indexedItems : List (Entry msg) -> List (Menu.ItemWithIndex (Item msg))
indexedItems =
    Menu.index >> Menu.items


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


{-| Returns an item variant's DOM value.
-}
itemVariantName : ItemVariant -> String
itemVariantName variant =
    case variant of
        Default ->
            "default"

        Destructive ->
            "destructive"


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
