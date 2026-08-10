module ChadCn.Command exposing
    ( Config
    , Entry
    , Item
    , Model
    , Msg
    , dialog
    , empty
    , group
    , highlightFirst
    , init
    , item
    , new
    , newItem
    , separator
    , shortcut
    , update
    , view
    , withAttributes
    , withContent
    , withInputAttributes
    , withInputPlaceholder
    , withInputValue
    , withItemAttributes
    , withItemChecked
    , withItemDisabled
    , withListAttributes
    )

{-| Provides a shadcn Base UI and Nova-style command menu intended for extraction into a standalone package.
-}

import ChadCn.Dialog as Dialog
import ChadCn.Icon as Icon
import Html exposing (Attribute, Html, div, span)
import Html.Attributes exposing (attribute, autocomplete, class, id, placeholder, style, tabindex, value)
import Html.Events
import Json.Decode as Decode
import Svg.Attributes as SvgAttributes
import Task


{-| Holds the highlighted command item.
-}
type Model
    = Model (Maybe String)


{-| Describes command interactions.
-}
type Msg
    = Highlighted String
    | PressedKey CommandKey
    | Selected String


{-| Describes a command menu and its caller-owned content.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Entry msg)
        , id : String
        , inputAttributes : List (Attribute msg)
        , inputPlaceholder : Maybe String
        , inputValue : String
        , listAttributes : List (Attribute msg)
        , onInput : String -> msg
        , translate : Msg -> msg
        }


{-| Describes one command-list element.
-}
type Entry msg
    = EmptyEntry (List (Attribute msg)) (List (Html msg))
    | GroupEntry (List (Attribute msg)) (List (Html msg)) (List (Item msg))
    | ItemEntry (Item msg)
    | SeparatorEntry (List (Attribute msg))


{-| Describes one selectable command.
-}
type Item msg
    = Item
        { attributes : List (Attribute msg)
        , checked : Bool
        , content : List (Html msg)
        , disabled : Bool
        , id : String
        , label : String
        , onSelect : msg
        }


{-| Describes keyboard navigation commands.
-}
type CommandKey
    = Activate
    | FocusNext
    | FocusPrevious


{-| Creates command state without a highlighted item.
-}
init : Model
init =
    Model Nothing


{-| Creates a command menu with a controlled input.
-}
new : String -> (Msg -> msg) -> (String -> msg) -> Config msg
new componentId translate onInput =
    Config
        { attributes = []
        , content = []
        , id = componentId
        , inputAttributes = []
        , inputPlaceholder = Nothing
        , inputValue = ""
        , listAttributes = []
        , onInput = onInput
        , translate = translate
        }


{-| Adds native attributes to the command root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the caller-owned command-list content.
-}
withContent : List (Entry msg) -> Config msg -> Config msg
withContent content (Config configuration) =
    Config { configuration | content = content }


{-| Adds native attributes to the command input.
-}
withInputAttributes : List (Attribute msg) -> Config msg -> Config msg
withInputAttributes attributes (Config configuration) =
    Config
        { configuration
            | inputAttributes = configuration.inputAttributes ++ attributes
        }


{-| Sets the command input placeholder.
-}
withInputPlaceholder : String -> Config msg -> Config msg
withInputPlaceholder placeholder (Config configuration) =
    Config { configuration | inputPlaceholder = Just placeholder }


{-| Sets the controlled command input value.
-}
withInputValue : String -> Config msg -> Config msg
withInputValue value (Config configuration) =
    Config { configuration | inputValue = value }


{-| Adds native attributes to the command list.
-}
withListAttributes : List (Attribute msg) -> Config msg -> Config msg
withListAttributes attributes (Config configuration) =
    Config { configuration | listAttributes = configuration.listAttributes ++ attributes }


{-| Creates an enabled command item.
-}
newItem : String -> String -> msg -> List (Html msg) -> Item msg
newItem itemId label onSelect content =
    Item
        { attributes = []
        , checked = False
        , content = content
        , disabled = False
        , id = itemId
        , label = label
        , onSelect = onSelect
        }


{-| Adds native attributes to a command item.
-}
withItemAttributes : List (Attribute msg) -> Item msg -> Item msg
withItemAttributes attributes (Item configuration) =
    Item { configuration | attributes = configuration.attributes ++ attributes }


{-| Controls whether a command item displays its checked state.
-}
withItemChecked : Bool -> Item msg -> Item msg
withItemChecked checked (Item configuration) =
    Item { configuration | checked = checked }


{-| Controls whether a command item accepts interaction.
-}
withItemDisabled : Bool -> Item msg -> Item msg
withItemDisabled disabled (Item configuration) =
    Item { configuration | disabled = disabled }


{-| Adds a command item to declarative list content.
-}
item : Item msg -> Entry msg
item =
    ItemEntry


{-| Creates command empty-state content.
-}
empty : List (Attribute msg) -> List (Html msg) -> Entry msg
empty attributes content =
    EmptyEntry attributes content


{-| Creates a labeled group of command items.
-}
group : List (Attribute msg) -> List (Html msg) -> List (Item msg) -> Entry msg
group attributes heading items =
    GroupEntry attributes heading items


{-| Creates a command-list separator.
-}
separator : List (Attribute msg) -> Entry msg
separator attributes =
    SeparatorEntry attributes


{-| Renders trailing shortcut text.
-}
shortcut : List (Attribute msg) -> List (Html msg) -> Html msg
shortcut attributes content =
    span
        ([ attribute "data-slot" "command-shortcut"
         , class "ml-auto text-xs tracking-widest text-muted-foreground group-data-selected/command-item:text-foreground"
         ]
            ++ attributes
        )
        content


{-| Highlights the first enabled command item.
-}
highlightFirst : Config msg -> Model -> Model
highlightFirst config _ =
    Model (List.head (enabledItemIds config))


{-| Applies a command interaction.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update config message model =
    case message of
        Highlighted itemId ->
            if List.member itemId (enabledItemIds config) then
                ( Model (Just itemId), Cmd.none )

            else
                ( model, Cmd.none )

        PressedKey key ->
            handleKey key config model

        Selected itemId ->
            selectItem itemId config model


{-| Renders a command menu inside a configured dialog.
-}
dialog : Dialog.Model -> Dialog.Config msg -> Model -> Config msg -> Html msg
dialog dialogModel dialogConfig model config =
    dialogConfig
        |> Dialog.withCloseButton False
        |> Dialog.withVisuallyHiddenHeader True
        |> Dialog.withContentAttributes
            [ class "overflow-hidden rounded-xl! p-0"
            , style "top" "33.333333%"
            , style "translate" "-50% 0"
            ]
        |> Dialog.withContent [ view model config ]
        |> Dialog.view dialogModel


{-| Renders a configured command menu.
-}
view : Model -> Config msg -> Html msg
view model ((Config configuration) as config) =
    div
        ([ attribute "data-slot" "command"
         , class "flex size-full flex-col overflow-hidden rounded-xl! bg-popover p-1 text-popover-foreground"
         ]
            ++ configuration.attributes
        )
        [ viewInput model config
        , viewList model config
        ]


{-| Renders the command combobox input.
-}
viewInput : Model -> Config msg -> Html msg
viewInput (Model highlighted) (Config configuration) =
    div
        [ attribute "data-slot" "command-input-wrapper"
        , class "p-1 pb-0"
        ]
        [ div
            [ attribute "data-slot" "input-group"
            , attribute "role" "group"
            , class "group/input-group cn-input-group border-input dark:bg-input/30 has-[[data-slot=input-group-control]:focus-visible]:border-ring has-[[data-slot=input-group-control]:focus-visible]:ring-ring/50 has-[[data-slot][aria-invalid=true]]:ring-destructive/20 has-[[data-slot][aria-invalid=true]]:border-destructive dark:has-[[data-slot][aria-invalid=true]]:ring-destructive/40 has-disabled:bg-input/50 dark:has-disabled:bg-input/80 h-8 rounded-lg border transition-colors in-data-[slot=combobox-content]:focus-within:border-inherit in-data-[slot=combobox-content]:focus-within:ring-0 has-disabled:opacity-50 has-[[data-slot=input-group-control]:focus-visible]:ring-3 has-[[data-slot][aria-invalid=true]]:ring-3 has-[>[data-align=block-end]]:h-auto has-[>[data-align=block-end]]:flex-col has-[>[data-align=block-start]]:h-auto has-[>[data-align=block-start]]:flex-col has-[>[data-align=block-end]]:[&>input]:pt-3 has-[>[data-align=block-start]]:[&>input]:pb-3 has-[>[data-align=inline-end]]:[&>input]:pr-1.5 has-[>[data-align=inline-start]]:[&>input]:pl-1.5 relative flex h-8! w-full min-w-0 items-center rounded-lg! border-input/30 bg-input/30 shadow-none! outline-none"
            ]
            [ Html.input
                ([ id (inputId configuration.id)
                 , attribute "data-slot" "command-input"
                 , attribute "role" "combobox"
                 , attribute "aria-autocomplete" "list"
                 , attribute "aria-controls" (listId configuration.id)
                 , attribute "aria-expanded" "true"
                 , attribute "aria-label" "Search commands"
                 , autocomplete False
                 , class "cn-input dark:bg-input/30 border-input focus-visible:border-ring focus-visible:ring-ring/50 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive dark:aria-invalid:border-destructive/50 disabled:bg-input/50 dark:disabled:bg-input/80 h-8 rounded-lg border px-2.5 py-1 text-base transition-colors file:h-6 file:text-sm file:font-medium focus-visible:ring-3 aria-invalid:ring-3 md:text-sm cn-input-group-input rounded-none border-0 shadow-none ring-0 focus-visible:ring-0 disabled:bg-transparent aria-invalid:ring-0 dark:bg-transparent dark:disabled:bg-transparent w-full min-w-0 flex-1 bg-transparent text-sm outline-hidden disabled:cursor-not-allowed disabled:opacity-50"
                 , inputKeydown configuration.translate
                 , Html.Events.onInput configuration.onInput
                 , value configuration.inputValue
                 ]
                    ++ activeDescendantAttributes configuration.id highlighted
                    ++ placeholderAttributes configuration.inputPlaceholder
                    ++ configuration.inputAttributes
                )
                []
            , div
                [ attribute "data-align" "inline-end"
                , attribute "data-slot" "input-group-addon"
                , attribute "role" "group"
                , class "cn-input-group-addon text-muted-foreground h-auto gap-2 py-1.5 text-sm font-medium group-data-[disabled=true]/input-group:opacity-50 [&>kbd]:rounded-[calc(var(--radius)-5px)] [&>svg:not([class*='size-'])]:size-4 cn-input-group-addon-align-inline-end has-[>button]:mr-[-0.3rem] has-[>kbd]:mr-[-0.15rem] order-last flex cursor-text items-center justify-center pr-2 pl-2! select-none"
                ]
                [ Icon.renderWith
                    [ SvgAttributes.class "size-4 shrink-0 opacity-50" ]
                    Icon.Search
                ]
            ]
        ]


{-| Returns an optional input placeholder attribute.
-}
placeholderAttributes : Maybe String -> List (Attribute msg)
placeholderAttributes configuredPlaceholder =
    configuredPlaceholder
        |> Maybe.map (\inputPlaceholder -> [ placeholder inputPlaceholder ])
        |> Maybe.withDefault []


{-| Renders the scrollable command list.
-}
viewList : Model -> Config msg -> Html msg
viewList model (Config configuration) =
    div
        ([ id (listId configuration.id)
         , attribute "data-slot" "command-list"
         , attribute "role" "listbox"
         , class "scrollbar-none max-h-72 scroll-py-1 overflow-x-hidden overflow-y-auto outline-none"
         , tabindex -1
         ]
            ++ configuration.listAttributes
        )
        (List.indexedMap (viewEntry model configuration) configuration.content)


{-| Renders one command-list entry.
-}
viewEntry : Model -> { config | id : String, translate : Msg -> msg } -> Int -> Entry msg -> Html msg
viewEntry model configuration index entry =
    case entry of
        EmptyEntry attributes content ->
            div
                ([ attribute "data-slot" "command-empty"
                 , attribute "role" "status"
                 , class "py-6 text-center text-sm"
                 ]
                    ++ attributes
                )
                content

        GroupEntry attributes heading items ->
            let
                headingId =
                    groupHeadingId configuration.id index
            in
            div
                ([ attribute "data-slot" "command-group"
                 , attribute "cmdk-group" ""
                 , attribute "aria-labelledby" headingId
                 , attribute "role" "group"
                 , class "overflow-hidden p-1 text-foreground"
                 ]
                    ++ attributes
                )
                [ div
                    [ id headingId
                    , attribute "cmdk-group-heading" ""
                    , class "px-2 py-1.5 text-xs font-medium text-muted-foreground"
                    ]
                    heading
                , div
                    [ attribute "cmdk-group-items" ""
                    , attribute "role" "presentation"
                    ]
                    (List.map (viewItem model configuration) items)
                ]

        ItemEntry commandItem ->
            viewItem model configuration commandItem

        SeparatorEntry attributes ->
            div
                ([ attribute "data-slot" "command-separator"
                 , attribute "aria-orientation" "horizontal"
                 , attribute "role" "separator"
                 , class "-mx-1 h-px bg-border"
                 ]
                    ++ attributes
                )
                []


{-| Renders one selectable command item.
-}
viewItem : Model -> { config | id : String, translate : Msg -> msg } -> Item msg -> Html msg
viewItem (Model highlighted) configuration (Item itemConfiguration) =
    let
        selected =
            highlighted == Just itemConfiguration.id

        stateAttributes =
            [ attribute "aria-disabled" (boolString itemConfiguration.disabled)
            , attribute "aria-label" itemConfiguration.label
            , attribute "aria-selected" (boolString selected)
            , attribute "role" "option"
            ]
                ++ (if itemConfiguration.disabled then
                        [ attribute "data-disabled" "true" ]

                    else
                        [ Html.Events.onClick (configuration.translate (Selected itemConfiguration.id))
                        , Html.Events.onMouseEnter (configuration.translate (Highlighted itemConfiguration.id))
                        ]
                   )
                ++ (if selected then
                        [ attribute "data-selected" "true" ]

                    else
                        []
                   )
                ++ (if itemConfiguration.checked then
                        [ attribute "data-checked" "true" ]

                    else
                        []
                   )
    in
    div
        (itemConfiguration.attributes
            ++ [ id (itemDomId configuration.id itemConfiguration.id)
               , attribute "data-slot" "command-item"
               , attribute "cmdk-item" ""
               , class "group/command-item relative flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-hidden select-none in-data-[slot=dialog-content]:rounded-lg! data-[disabled=true]:pointer-events-none data-[disabled=true]:opacity-50 data-selected:bg-muted data-selected:text-foreground [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 data-selected:*:[svg]:text-foreground"
               ]
            ++ stateAttributes
        )
        (itemConfiguration.content
            ++ [ Icon.renderWith
                    [ SvgAttributes.class "ml-auto opacity-0 group-has-data-[slot=command-shortcut]/command-item:hidden group-data-[checked=true]/command-item:opacity-100" ]
                    Icon.Check
               ]
        )


{-| Handles one keyboard navigation command.
-}
handleKey : CommandKey -> Config msg -> Model -> ( Model, Cmd msg )
handleKey key config ((Model highlighted) as model) =
    let
        ids =
            enabledItemIds config
    in
    case key of
        Activate ->
            highlighted
                |> Maybe.map (\itemId -> selectItem itemId config model)
                |> Maybe.withDefault ( model, Cmd.none )

        FocusNext ->
            ( Model (adjacentItem False ids highlighted), Cmd.none )

        FocusPrevious ->
            ( Model (adjacentItem True ids highlighted), Cmd.none )


{-| Selects an enabled command item.
-}
selectItem : String -> Config msg -> Model -> ( Model, Cmd msg )
selectItem itemId config model =
    allItems config
        |> List.filter
            (\(Item configuration) ->
                configuration.id == itemId && not configuration.disabled
            )
        |> List.head
        |> Maybe.map
            (\(Item configuration) ->
                ( Model (Just itemId), schedule configuration.onSelect )
            )
        |> Maybe.withDefault ( model, Cmd.none )


{-| Finds an adjacent enabled item with wrapping.
-}
adjacentItem : Bool -> List String -> Maybe String -> Maybe String
adjacentItem backwards ids highlighted =
    let
        ordered =
            if backwards then
                List.reverse ids

            else
                ids

        remaining =
            highlighted
                |> Maybe.map (\current -> dropThrough current ordered)
                |> Maybe.withDefault ordered
    in
    List.head (remaining ++ ordered)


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


{-| Returns every command item in presentation order.
-}
allItems : Config msg -> List (Item msg)
allItems (Config configuration) =
    List.concatMap entryItems configuration.content


{-| Returns command items contained by one list entry.
-}
entryItems : Entry msg -> List (Item msg)
entryItems entry =
    case entry of
        EmptyEntry _ _ ->
            []

        GroupEntry _ _ items ->
            items

        ItemEntry commandItem ->
            [ commandItem ]

        SeparatorEntry _ ->
            []


{-| Returns enabled command item identifiers in presentation order.
-}
enabledItemIds : Config msg -> List String
enabledItemIds config =
    allItems config
        |> List.filter (\(Item configuration) -> not configuration.disabled)
        |> List.map (\(Item configuration) -> configuration.id)


{-| Decodes command navigation keys from the input.
-}
inputKeydown : (Msg -> msg) -> Attribute msg
inputKeydown translate =
    Html.Events.custom "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    case key of
                        "ArrowDown" ->
                            keyboardEvent (translate (PressedKey FocusNext))

                        "ArrowUp" ->
                            keyboardEvent (translate (PressedKey FocusPrevious))

                        "Enter" ->
                            keyboardEvent (translate (PressedKey Activate))

                        _ ->
                            Decode.fail "Not a command navigation key"
                )
        )


{-| Creates a prevented keyboard event result.
-}
keyboardEvent : msg -> Decode.Decoder { message : msg, preventDefault : Bool, stopPropagation : Bool }
keyboardEvent message =
    Decode.succeed
        { message = message
        , preventDefault = True
        , stopPropagation = True
        }


{-| Returns an active-descendant attribute when an item is highlighted.
-}
activeDescendantAttributes : String -> Maybe String -> List (Attribute msg)
activeDescendantAttributes componentId highlighted =
    highlighted
        |> Maybe.map (\itemId -> [ attribute "aria-activedescendant" (itemDomId componentId itemId) ])
        |> Maybe.withDefault []


{-| Routes a message through the Elm runtime.
-}
schedule : msg -> Cmd msg
schedule message =
    Task.succeed message
        |> Task.perform identity


{-| Returns an HTML boolean string.
-}
boolString : Bool -> String
boolString value =
    if value then
        "true"

    else
        "false"


{-| Returns the command input identifier.
-}
inputId : String -> String
inputId componentId =
    componentId ++ "-input"


{-| Returns one command item identifier.
-}
itemDomId : String -> String -> String
itemDomId componentId itemId =
    componentId ++ "-item-" ++ itemId


{-| Returns one command group heading identifier.
-}
groupHeadingId : String -> Int -> String
groupHeadingId componentId index =
    componentId ++ "-group-" ++ String.fromInt index ++ "-heading"


{-| Returns the command list identifier.
-}
listId : String -> String
listId componentId =
    componentId ++ "-list"
