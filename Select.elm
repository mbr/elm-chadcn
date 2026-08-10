module ChadCn.Select exposing
    ( Align(..)
    , Config
    , Entry
    , Item
    , Model
    , Msg
    , Side(..)
    , Size(..)
    , addEntry
    , group
    , init
    , isOpen
    , item
    , label
    , new
    , newItem
    , selected
    , separator
    , setSelected
    , subscriptions
    , update
    , view
    , withAlign
    , withAlignOffset
    , withAriaLabel
    , withContent
    , withContentAttributes
    , withDisabled
    , withItemAttributes
    , withItemContent
    , withItemDisabled
    , withPlaceholder
    , withSide
    , withSideOffset
    , withSize
    , withTriggerAttributes
    )

{-| Provides a shadcn Base UI and Nova-style select intended for extraction into a standalone package.
-}

import Browser.Dom as Dom
import Browser.Events
import ChadCn.Icon as Icon
import Html exposing (Attribute, Html, button, div, span, text)
import Html.Attributes exposing (attribute, class, disabled, id, style, tabindex, type_)
import Html.Events
import Json.Decode as Decode
import Svg.Attributes as SvgAttributes
import Task


{-| Controls popup alignment along its anchor.
-}
type Align
    = Start
    | Center
    | End


{-| Controls the preferred side of the popup.
-}
type Side
    = Top
    | Bottom
    | Left
    | Right


{-| Controls trigger sizing.
-}
type Size
    = Default
    | Small


{-| Holds select interaction state.
-}
type Model
    = Model State


{-| Holds internal select state.
-}
type alias State =
    { anchor : Maybe Dom.Element
    , highlighted : Maybe Int
    , id : String
    , open : Bool
    , popup : Maybe Dom.Element
    , selected : Maybe String
    , viewport : Maybe Dom.Viewport
    }


{-| Describes messages handled by a select.
-}
type Msg
    = Dismissed
    | FinishedDomAction
    | FinishedScroll (Result Dom.Error ())
    | Focused Int
    | Hovered Int
    | MeasuredAnchor (Result Dom.Error Dom.Element)
    | MeasuredPopup (Result Dom.Error Dom.Element)
    | MeasuredViewport (Result Dom.Error Dom.Viewport)
    | PressedListKey ListKey
    | PressedScrollButton ScrollDirection
    | PressedTrigger
    | PressedTriggerKey OpenFocus
    | RequestedViewportMeasurement
    | Resized Int Int
    | Selected Int
    | StoppedPropagation


{-| Describes one declarative select entry.
-}
type Entry msg
    = GroupEntry (List (Attribute msg)) (List (Entry msg))
    | ItemEntry (Item msg)
    | LabelEntry (List (Attribute msg)) (List (Html msg))
    | SeparatorEntry (List (Attribute msg))


{-| Describes one selectable item.
-}
type Item msg
    = Item
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , disabled : Bool
        , label : String
        , value : String
        }


{-| Describes a complete select control.
-}
type Config msg
    = Config (ConfigValues msg)


{-| Holds values configured for a select.
-}
type alias ConfigValues msg =
    { align : Align
    , alignOffset : Float
    , ariaLabel : Maybe String
    , content : List (Entry msg)
    , contentAttributes : List (Attribute msg)
    , disabled : Bool
    , onValueChange : String -> msg
    , placeholder : Maybe String
    , side : Side
    , sideOffset : Float
    , size : Size
    , translate : Msg -> msg
    , triggerAttributes : List (Attribute msg)
    }


{-| Associates an item with its traversal index.
-}
type alias IndexedItem msg =
    { index : Int
    , item : Item msg
    }


{-| Tracks indexes while rendering select content.
-}
type alias RenderState =
    { groupIndex : Int
    , itemIndex : Int
    }


{-| Carries shared values while rendering select entries.
-}
type alias ViewContext msg =
    { groupLabelId : Maybe String
    , highlighted : Maybe Int
    , selected : Maybe String
    , selectId : String
    , translate : Msg -> msg
    }


{-| Describes keyboard actions within an open listbox.
-}
type ListKey
    = Activate
    | CloseForTab
    | CloseWithEscape
    | FocusFirst
    | FocusLast
    | FocusNext
    | FocusPrevious


{-| Controls initial focus when opening the listbox.
-}
type OpenFocus
    = SelectedOrFirst
    | SelectedOrLast


{-| Controls listbox scrolling.
-}
type ScrollDirection
    = ScrollUp
    | ScrollDown


{-| Describes collision-adjusted popup placement.
-}
type alias Placement =
    { availableHeight : Float
    , left : Float
    , side : Side
    , top : Float
    , transformOrigin : String
    }


{-| Creates closed select state with a stable DOM identifier and optional value.
-}
init : String -> Maybe String -> Model
init selectId selectedValue =
    Model
        { anchor = Nothing
        , highlighted = Nothing
        , id = selectId
        , open = False
        , popup = Nothing
        , selected = selectedValue
        , viewport = Nothing
        }


{-| Returns whether the popup is open.
-}
isOpen : Model -> Bool
isOpen (Model state) =
    state.open


{-| Returns the selected item value.
-}
selected : Model -> Maybe String
selected (Model state) =
    state.selected


{-| Replaces the selected value without emitting a change callback.
-}
setSelected : Maybe String -> Model -> Model
setSelected value (Model state) =
    Model { state | selected = value }


{-| Creates an empty select configuration.
-}
new : (Msg -> msg) -> (String -> msg) -> Config msg
new translate onValueChange =
    Config
        { align = Center
        , alignOffset = 0
        , ariaLabel = Nothing
        , content = []
        , contentAttributes = []
        , disabled = False
        , onValueChange = onValueChange
        , placeholder = Nothing
        , side = Bottom
        , sideOffset = 4
        , size = Default
        , translate = translate
        , triggerAttributes = []
        }


{-| Creates an enabled item whose visible content is its label.
-}
newItem : String -> String -> Item msg
newItem value itemLabel =
    Item
        { attributes = []
        , content = [ text itemLabel ]
        , disabled = False
        , label = itemLabel
        , value = value
        }


{-| Creates a group of related select entries.
-}
group : List (Attribute msg) -> List (Entry msg) -> Entry msg
group attributes entries =
    GroupEntry attributes entries


{-| Creates a select group label.
-}
label : List (Attribute msg) -> List (Html msg) -> Entry msg
label attributes content =
    LabelEntry attributes content


{-| Creates a select separator.
-}
separator : List (Attribute msg) -> Entry msg
separator attributes =
    SeparatorEntry attributes


{-| Converts an item to declarative select content.
-}
item : Item msg -> Entry msg
item =
    ItemEntry


{-| Appends one entry to the select content.
-}
addEntry : Entry msg -> Config msg -> Config msg
addEntry entry (Config configuration) =
    Config { configuration | content = configuration.content ++ [ entry ] }


{-| Sets the complete select content.
-}
withContent : List (Entry msg) -> Config msg -> Config msg
withContent content (Config configuration) =
    Config { configuration | content = content }


{-| Sets the trigger's accessible label.
-}
withAriaLabel : String -> Config msg -> Config msg
withAriaLabel ariaLabel (Config configuration) =
    Config { configuration | ariaLabel = Just ariaLabel }


{-| Sets placeholder text shown without a selection.
-}
withPlaceholder : String -> Config msg -> Config msg
withPlaceholder placeholder (Config configuration) =
    Config { configuration | placeholder = Just placeholder }


{-| Sets whether the select accepts interaction.
-}
withDisabled : Bool -> Config msg -> Config msg
withDisabled isDisabled (Config configuration) =
    Config { configuration | disabled = isDisabled }


{-| Sets the trigger size.
-}
withSize : Size -> Config msg -> Config msg
withSize size (Config configuration) =
    Config { configuration | size = size }


{-| Adds native attributes to the trigger.
-}
withTriggerAttributes : List (Attribute msg) -> Config msg -> Config msg
withTriggerAttributes attributes (Config configuration) =
    Config
        { configuration
            | triggerAttributes = configuration.triggerAttributes ++ attributes
        }


{-| Adds native attributes to the popup.
-}
withContentAttributes : List (Attribute msg) -> Config msg -> Config msg
withContentAttributes attributes (Config configuration) =
    Config
        { configuration
            | contentAttributes = configuration.contentAttributes ++ attributes
        }


{-| Sets the popup alignment.
-}
withAlign : Align -> Config msg -> Config msg
withAlign align (Config configuration) =
    Config { configuration | align = align }


{-| Offsets the popup along its alignment axis.
-}
withAlignOffset : Float -> Config msg -> Config msg
withAlignOffset offset (Config configuration) =
    Config { configuration | alignOffset = offset }


{-| Sets the preferred popup side.
-}
withSide : Side -> Config msg -> Config msg
withSide side (Config configuration) =
    Config { configuration | side = side }


{-| Sets the distance between the trigger and popup.
-}
withSideOffset : Float -> Config msg -> Config msg
withSideOffset offset (Config configuration) =
    Config { configuration | sideOffset = offset }


{-| Adds native attributes to an item.
-}
withItemAttributes : List (Attribute msg) -> Item msg -> Item msg
withItemAttributes attributes (Item configuration) =
    Item { configuration | attributes = configuration.attributes ++ attributes }


{-| Replaces an item's visible content while retaining its accessible label.
-}
withItemContent : List (Html msg) -> Item msg -> Item msg
withItemContent content (Item configuration) =
    Item { configuration | content = content }


{-| Sets whether an item can be selected.
-}
withItemDisabled : Bool -> Item msg -> Item msg
withItemDisabled isDisabled (Item configuration) =
    Item { configuration | disabled = isDisabled }


{-| Applies a select event.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update ((Config configuration) as config) message ((Model state) as model) =
    case message of
        Dismissed ->
            ( close model, Cmd.none )

        FinishedDomAction ->
            ( model, Cmd.none )

        FinishedScroll _ ->
            if state.open then
                ( model, measureViewport configuration.translate state.id )

            else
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
                        ( Model { state | popup = Just popup }
                        , measureViewport configuration.translate state.id
                        )

                    else
                        ( model, Cmd.none )

                Err _ ->
                    ( close model, Cmd.none )

        MeasuredViewport result ->
            case result of
                Ok viewport ->
                    if state.open then
                        ( Model { state | viewport = Just viewport }, Cmd.none )

                    else
                        ( model, Cmd.none )

                Err _ ->
                    ( model, Cmd.none )

        PressedListKey key ->
            handleListKey config key model

        PressedScrollButton direction ->
            scrollList configuration.translate direction model

        PressedTrigger ->
            if state.open then
                ( close model, Cmd.none )

            else
                openSelect SelectedOrFirst config model

        PressedTriggerKey openFocus ->
            openSelect openFocus config model

        RequestedViewportMeasurement ->
            if state.open then
                ( model, measureViewport configuration.translate state.id )

            else
                ( model, Cmd.none )

        Resized _ _ ->
            if state.open then
                ( Model
                    { state
                        | anchor = Nothing
                        , popup = Nothing
                        , viewport = Nothing
                    }
                , measureAnchor configuration.translate state.id
                )

            else
                ( model, Cmd.none )

        Selected index ->
            selectItem config index model

        StoppedPropagation ->
            ( model, Cmd.none )


{-| Subscribes to dismissal and repositioning while open.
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


{-| Renders the select trigger and optional popup.
-}
view : Model -> Config msg -> Html msg
view (Model state) ((Config configuration) as config) =
    div
        [ class "relative"
        , Html.Events.stopPropagationOn "mousedown"
            (Decode.succeed ( configuration.translate StoppedPropagation, True ))
        ]
        (viewTrigger state configuration
            :: (if state.open then
                    [ viewPortal state config ]

                else
                    []
               )
        )


{-| Renders the select trigger.
-}
viewTrigger : State -> ConfigValues msg -> Html msg
viewTrigger state configuration =
    let
        selectedItem =
            selectedItemFor state.selected configuration.content

        placeholderVisible =
            selectedItem == Nothing
    in
    button
        ([ id (triggerId state.id)
         , attribute "data-slot" "select-trigger"
         , attribute "data-size" (sizeName configuration.size)
         , attribute "aria-expanded" (boolString state.open)
         , attribute "aria-haspopup" "listbox"
         , attribute "aria-controls" (contentId state.id)
         , attribute "role" "combobox"
         , type_ "button"
         , disabled configuration.disabled
         , class "cn-select-trigger border-input data-placeholder:text-muted-foreground dark:bg-input/30 dark:hover:bg-input/50 focus-visible:border-ring focus-visible:ring-ring/50 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive dark:aria-invalid:border-destructive/50 gap-1.5 rounded-lg border bg-transparent py-2 pr-2 pl-2.5 text-sm transition-colors select-none focus-visible:ring-3 aria-invalid:ring-3 data-[size=default]:h-8 data-[size=sm]:h-7 data-[size=sm]:rounded-[min(var(--radius-md),10px)] *:data-[slot=select-value]:gap-1.5 [&_svg:not([class*='size-'])]:size-4 flex w-fit items-center justify-between whitespace-nowrap outline-none disabled:cursor-not-allowed disabled:opacity-50 *:data-[slot=select-value]:line-clamp-1 *:data-[slot=select-value]:flex *:data-[slot=select-value]:items-center [&_svg]:pointer-events-none [&_svg]:shrink-0"
         , Html.Events.onClick (configuration.translate PressedTrigger)
         , triggerKeydown configuration.translate
         ]
            ++ ariaLabelAttributes configuration.ariaLabel
            ++ openAttributes state.open
            ++ placeholderAttributes placeholderVisible
            ++ configuration.triggerAttributes
        )
        [ viewValue configuration.placeholder selectedItem
        , Icon.renderWith
            [ SvgAttributes.class "cn-select-trigger-icon text-muted-foreground size-4 pointer-events-none" ]
            Icon.ChevronDown
        ]


{-| Renders the selected item content or placeholder.
-}
viewValue : Maybe String -> Maybe (Item msg) -> Html msg
viewValue placeholder selectedItem =
    span
        [ attribute "data-slot" "select-value"
        , class "cn-select-value flex flex-1 text-left"
        ]
        (case selectedItem of
            Just (Item configuration) ->
                configuration.content

            Nothing ->
                [ text (Maybe.withDefault "" placeholder) ]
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
                            keyboardEvent (translate (PressedTriggerKey SelectedOrFirst)) True

                        "ArrowUp" ->
                            keyboardEvent (translate (PressedTriggerKey SelectedOrLast)) True

                        "Enter" ->
                            keyboardEvent (translate (PressedTriggerKey SelectedOrFirst)) True

                        " " ->
                            keyboardEvent (translate (PressedTriggerKey SelectedOrFirst)) True

                        _ ->
                            Decode.fail "Not a select trigger key"
                )
        )


{-| Renders the positioned select popup.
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
        [ attribute "data-slot" "select-portal"
        , class "contents"
        ]
        [ div
            (positionerAttributes configuration state maybePlacement actualSide)
            [ viewPopup state config actualSide ]
        ]


{-| Returns popup positioner attributes.
-}
positionerAttributes : ConfigValues msg -> State -> Maybe Placement -> Side -> List (Attribute msg)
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


{-| Renders the popup, scroll controls, and listbox.
-}
viewPopup : State -> Config msg -> Side -> Html msg
viewPopup state (Config configuration) actualSide =
    -- TODO: Restore the removed popup entry animation without external CSS.
    div
        (configuration.contentAttributes
            ++ [ id (contentId state.id)
               , attribute "data-slot" "select-content"
               , attribute "data-align-trigger" "true"
               , attribute "data-open" ""
               , attribute "data-align" (alignName configuration.align)
               , attribute "data-side" (sideName actualSide)
               , class "cn-select-content bg-popover text-popover-foreground ring-foreground/10 min-w-36 rounded-lg shadow-md ring-1 cn-select-content-logical cn-menu-target cn-menu-translucent bg-popover/70 before:pointer-events-none before:absolute before:inset-0 before:-z-1 before:rounded-[inherit] before:backdrop-blur-2xl before:backdrop-saturate-150 **:data-[slot$=-item]:focus:bg-foreground/10 **:data-[slot$=-item]:data-highlighted:bg-foreground/10 **:data-[slot$=-separator]:bg-foreground/5 **:data-[slot$=-trigger]:focus:bg-foreground/10 **:data-[slot$=-trigger]:aria-expanded:bg-foreground/10! **:data-[variant=destructive]:focus:bg-foreground/10! **:data-[variant=destructive]:text-accent-foreground! **:data-[variant=destructive]:**:text-accent-foreground! relative isolate z-50 max-h-(--available-height) w-(--anchor-width) origin-(--transform-origin) overflow-x-hidden overflow-y-auto outline-none"
               , Html.Events.on "scroll"
                    (Decode.succeed (configuration.translate RequestedViewportMeasurement))
               ]
        )
        (viewScrollUp state configuration.translate
            ++ [ viewListbox state configuration ]
            ++ viewScrollDown state configuration.translate
        )


{-| Renders all select entries inside their listbox.
-}
viewListbox : State -> ConfigValues msg -> Html msg
viewListbox state configuration =
    let
        ( children, _ ) =
            viewEntries
                { groupLabelId = Nothing
                , highlighted = state.highlighted
                , selected = state.selected
                , selectId = state.id
                , translate = configuration.translate
                }
                { groupIndex = 0, itemIndex = 0 }
                configuration.content
    in
    div
        ([ attribute "role" "listbox"
         , attribute "aria-labelledby" (triggerId state.id)
         , tabindex -1
         , listKeydown configuration.translate
         ]
            ++ activeDescendantAttributes state
        )
        children


{-| Decodes keyboard commands within the listbox.
-}
listKeydown : (Msg -> msg) -> Attribute msg
listKeydown translate =
    Html.Events.custom "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    case key of
                        "ArrowDown" ->
                            keyboardEvent (translate (PressedListKey FocusNext)) True

                        "ArrowUp" ->
                            keyboardEvent (translate (PressedListKey FocusPrevious)) True

                        "Home" ->
                            keyboardEvent (translate (PressedListKey FocusFirst)) True

                        "End" ->
                            keyboardEvent (translate (PressedListKey FocusLast)) True

                        "Enter" ->
                            keyboardEvent (translate (PressedListKey Activate)) True

                        " " ->
                            keyboardEvent (translate (PressedListKey Activate)) True

                        "Escape" ->
                            keyboardEvent (translate (PressedListKey CloseWithEscape)) True

                        "Tab" ->
                            keyboardEvent (translate (PressedListKey CloseForTab)) False

                        _ ->
                            Decode.fail "Not a select listbox key"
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


{-| Renders entries while assigning stable group and item indexes.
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


{-| Renders one select entry.
-}
viewEntry : ViewContext msg -> RenderState -> Entry msg -> ( Html msg, RenderState )
viewEntry context renderState entry =
    case entry of
        GroupEntry attributes entries ->
            let
                groupId =
                    context.selectId ++ "-group-" ++ String.fromInt renderState.groupIndex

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
                       , attribute "data-slot" "select-group"
                       , attribute "role" "group"
                       , class "cn-select-group scroll-my-1 p-1"
                       ]
                    ++ labelAttributes
                )
                children
            , nextState
            )

        ItemEntry option ->
            ( viewItem context renderState.itemIndex option
            , { renderState | itemIndex = renderState.itemIndex + 1 }
            )

        LabelEntry attributes content ->
            ( div
                (attributes
                    ++ [ attribute "data-slot" "select-label"
                       , class "cn-select-label text-muted-foreground px-1.5 py-1 text-xs"
                       ]
                    ++ Maybe.withDefault [] (Maybe.map (\labelId -> [ id labelId ]) context.groupLabelId)
                )
                content
            , renderState
            )

        SeparatorEntry attributes ->
            ( div
                (attributes
                    ++ [ attribute "data-slot" "select-separator"
                       , attribute "aria-orientation" "horizontal"
                       , attribute "role" "separator"
                       , class "cn-select-separator bg-border -mx-1 my-1 h-px pointer-events-none"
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


{-| Renders one selectable item and its selection indicator.
-}
viewItem : ViewContext msg -> Int -> Item msg -> Html msg
viewItem context index (Item configuration) =
    let
        isSelected =
            context.selected == Just configuration.value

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
    in
    div
        (configuration.attributes
            ++ [ id (itemId context.selectId index)
               , attribute "data-slot" "select-item"
               , attribute "aria-label" configuration.label
               , attribute "aria-selected" (boolString isSelected)
               , attribute "role" "option"
               , tabindex -1
               , class "cn-select-item focus:bg-accent focus:text-accent-foreground not-data-[variant=destructive]:focus:**:text-accent-foreground gap-1.5 rounded-md py-1 pr-8 pl-1.5 text-sm [&_svg:not([class*='size-'])]:size-4 *:[span]:last:flex *:[span]:last:items-center *:[span]:last:gap-2 relative flex w-full cursor-default items-center outline-hidden select-none data-disabled:pointer-events-none data-disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0"
               ]
            ++ stateAttributes
        )
        [ span
            [ attribute "data-slot" "select-item-text"
            , class "cn-select-item-text flex flex-1 gap-2 shrink-0 whitespace-nowrap"
            ]
            configuration.content
        , span
            [ attribute "data-slot" "select-item-indicator"
            , class "cn-select-item-indicator pointer-events-none absolute right-2 flex size-4 items-center justify-center"
            ]
            (if isSelected then
                [ Icon.renderWith
                    [ SvgAttributes.class "cn-select-item-indicator-icon pointer-events-none" ]
                    Icon.Check
                ]

             else
                []
            )
        ]


{-| Renders the upward scroll control when content exists above the viewport.
-}
viewScrollUp : State -> (Msg -> msg) -> List (Html msg)
viewScrollUp state translate =
    if canScrollUp state.viewport then
        [ div
            [ attribute "data-slot" "select-scroll-up-button"
            , class "cn-select-scroll-up-button bg-popover z-10 flex cursor-default items-center justify-center py-1 [&_svg:not([class*='size-'])]:size-4 sticky top-0 w-full"
            , Html.Events.onClick (translate (PressedScrollButton ScrollUp))
            ]
            [ Icon.render Icon.ChevronUp ]
        ]

    else
        []


{-| Renders the downward scroll control when content exists below the viewport.
-}
viewScrollDown : State -> (Msg -> msg) -> List (Html msg)
viewScrollDown state translate =
    if canScrollDown state.viewport then
        [ div
            [ attribute "data-slot" "select-scroll-down-button"
            , class "cn-select-scroll-down-button bg-popover z-10 flex cursor-default items-center justify-center py-1 [&_svg:not([class*='size-'])]:size-4 sticky bottom-0 w-full"
            , Html.Events.onClick (translate (PressedScrollButton ScrollDown))
            ]
            [ Icon.render Icon.ChevronDown ]
        ]

    else
        []


{-| Applies a keyboard action within the listbox.
-}
handleListKey : Config msg -> ListKey -> Model -> ( Model, Cmd msg )
handleListKey ((Config configuration) as config) key ((Model state) as model) =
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


{-| Opens the select and focuses the selected item or a boundary item.
-}
openSelect : OpenFocus -> Config msg -> Model -> ( Model, Cmd msg )
openSelect openFocus (Config configuration) (Model state) =
    let
        indexes =
            enabledIndexes configuration.content

        selectedIndex =
            selectedIndexFor state.selected configuration.content

        highlighted =
            case selectedIndex of
                Just index ->
                    Just index

                Nothing ->
                    case openFocus of
                        SelectedOrFirst ->
                            List.head indexes

                        SelectedOrLast ->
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
            , viewport = Nothing
        }
    , Cmd.batch
        [ measureAnchor configuration.translate state.id
        , focus configuration.translate focusId
        ]
    )


{-| Closes the popup and clears transient state.
-}
close : Model -> Model
close (Model state) =
    Model
        { state
            | anchor = Nothing
            , highlighted = Nothing
            , open = False
            , popup = Nothing
            , viewport = Nothing
        }


{-| Selects an enabled item, closes the popup, and emits its value.
-}
selectItem : Config msg -> Int -> Model -> ( Model, Cmd msg )
selectItem (Config configuration) index ((Model state) as model) =
    indexedItems configuration.content
        |> List.filter (\indexed -> indexed.index == index && not (itemDisabled indexed.item))
        |> List.head
        |> Maybe.map
            (\indexed ->
                let
                    value =
                        itemValue indexed.item
                in
                ( setSelected (Just value) (close model)
                , Cmd.batch
                    [ focus configuration.translate (triggerId state.id)
                    , schedule (configuration.onValueChange value)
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


{-| Moves focus to an adjacent enabled item with wrapping.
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


{-| Scrolls the popup by one item-sized increment.
-}
scrollList : (Msg -> msg) -> ScrollDirection -> Model -> ( Model, Cmd msg )
scrollList translate direction ((Model state) as model) =
    case state.viewport of
        Just viewport ->
            let
                delta =
                    case direction of
                        ScrollUp ->
                            -32

                        ScrollDown ->
                            32
            in
            ( model
            , Dom.setViewportOf (contentId state.id) viewport.viewport.x (viewport.viewport.y + delta)
                |> Task.attempt (translate << FinishedScroll)
            )

        Nothing ->
            ( model, Cmd.none )


{-| Returns whether content exists above a popup viewport.
-}
canScrollUp : Maybe Dom.Viewport -> Bool
canScrollUp viewport =
    viewport
        |> Maybe.map (\measured -> measured.viewport.y > 0)
        |> Maybe.withDefault False


{-| Returns whether content exists below a popup viewport.
-}
canScrollDown : Maybe Dom.Viewport -> Bool
canScrollDown viewport =
    viewport
        |> Maybe.map
            (\measured ->
                measured.viewport.y + measured.viewport.height < measured.scene.height
            )
        |> Maybe.withDefault False


{-| Returns the selected item when its value remains present.
-}
selectedItemFor : Maybe String -> List (Entry msg) -> Maybe (Item msg)
selectedItemFor selectedValue entries =
    case selectedValue of
        Just value ->
            indexedItems entries
                |> List.filter (\indexed -> itemValue indexed.item == value)
                |> List.head
                |> Maybe.map .item

        Nothing ->
            Nothing


{-| Returns the selected enabled item's traversal index.
-}
selectedIndexFor : Maybe String -> List (Entry msg) -> Maybe Int
selectedIndexFor selectedValue entries =
    case selectedValue of
        Just value ->
            indexedItems entries
                |> List.filter
                    (\indexed ->
                        itemValue indexed.item == value && not (itemDisabled indexed.item)
                    )
                |> List.head
                |> Maybe.map .index

        Nothing ->
            Nothing


{-| Drops values through the first matching value.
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


{-| Returns indexes of enabled items.
-}
enabledIndexes : List (Entry msg) -> List Int
enabledIndexes entries =
    indexedItems entries
        |> List.filter (not << itemDisabled << .item)
        |> List.map .index


{-| Assigns traversal indexes to every nested item.
-}
indexedItems : List (Entry msg) -> List (IndexedItem msg)
indexedItems entries =
    entries
        |> List.foldl indexEntry ( [], 0 )
        |> Tuple.first
        |> List.reverse


{-| Indexes one entry and its descendants.
-}
indexEntry : Entry msg -> ( List (IndexedItem msg), Int ) -> ( List (IndexedItem msg), Int )
indexEntry entry ( items, nextIndex ) =
    case entry of
        GroupEntry _ entries ->
            List.foldl indexEntry ( items, nextIndex ) entries

        ItemEntry option ->
            ( { index = nextIndex, item = option } :: items, nextIndex + 1 )

        LabelEntry _ _ ->
            ( items, nextIndex )

        SeparatorEntry _ ->
            ( items, nextIndex )


{-| Returns whether an item is disabled.
-}
itemDisabled : Item msg -> Bool
itemDisabled (Item configuration) =
    configuration.disabled


{-| Returns an item's selected value.
-}
itemValue : Item msg -> String
itemValue (Item configuration) =
    configuration.value


{-| Measures the trigger after the popup opens.
-}
measureAnchor : (Msg -> msg) -> String -> Cmd msg
measureAnchor translate selectId =
    Dom.getElement (triggerId selectId)
        |> Task.attempt (translate << MeasuredAnchor)


{-| Measures the popup after anchor sizing is available.
-}
measurePopup : (Msg -> msg) -> String -> Cmd msg
measurePopup translate selectId =
    Dom.getElement (contentId selectId)
        |> Task.attempt (translate << MeasuredPopup)


{-| Measures current popup scrolling.
-}
measureViewport : (Msg -> msg) -> String -> Cmd msg
measureViewport translate selectId =
    Dom.getViewportOf (contentId selectId)
        |> Task.attempt (translate << MeasuredViewport)


{-| Focuses an element and reports completion.
-}
focus : (Msg -> msg) -> String -> Cmd msg
focus translate elementId =
    Dom.focus elementId
        |> Task.attempt (always (translate FinishedDomAction))


{-| Schedules a caller-owned message after an internal transition.
-}
schedule : msg -> Cmd msg
schedule message =
    Task.perform identity (Task.succeed message)


{-| Calculates collision-adjusted popup placement.
-}
placement : ConfigValues msg -> Dom.Element -> Dom.Element -> Placement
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


{-| Returns a placement transform origin.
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


{-| Returns a horizontal alignment origin.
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


{-| Returns a vertical alignment origin.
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


{-| Returns a trigger size's DOM value.
-}
sizeName : Size -> String
sizeName size =
    case size of
        Default ->
            "default"

        Small ->
            "sm"


{-| Adds an accessible trigger label when configured.
-}
ariaLabelAttributes : Maybe String -> List (Attribute msg)
ariaLabelAttributes ariaLabel =
    case ariaLabel of
        Just value ->
            [ attribute "aria-label" value ]

        Nothing ->
            []


{-| Marks the trigger when its placeholder is visible.
-}
placeholderAttributes : Bool -> List (Attribute msg)
placeholderAttributes placeholderVisible =
    if placeholderVisible then
        [ attribute "data-placeholder" "" ]

    else
        []


{-| Marks the trigger while its popup is open.
-}
openAttributes : Bool -> List (Attribute msg)
openAttributes open =
    if open then
        [ attribute "data-open" ""
        , attribute "data-popup-open" ""
        ]

    else
        []


{-| Adds the active descendant to an open listbox.
-}
activeDescendantAttributes : State -> List (Attribute msg)
activeDescendantAttributes state =
    case state.highlighted of
        Just index ->
            [ attribute "aria-activedescendant" (itemId state.id index) ]

        Nothing ->
            []


{-| Returns a Boolean's ARIA value.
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
triggerId selectId =
    selectId ++ "-trigger"


{-| Returns the popup DOM identifier.
-}
contentId : String -> String
contentId selectId =
    selectId ++ "-content"


{-| Returns an item DOM identifier.
-}
itemId : String -> Int -> String
itemId selectId index =
    selectId ++ "-item-" ++ String.fromInt index
