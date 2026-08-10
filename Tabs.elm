module ChadCn.Tabs exposing
    ( Config
    , Model
    , Msg
    , Orientation(..)
    , Tab
    , Variant(..)
    , addTab
    , init
    , new
    , newTab
    , selected
    , setSelected
    , update
    , view
    , withAttributes
    , withListAttributes
    , withOrientation
    , withPanel
    , withPanelAttributes
    , withTabAttributes
    , withTabDisabled
    , withVariant
    )

{-| Provides shadcn Base UI and Nova-style tabs intended for extraction into a standalone package.
-}

import Browser.Dom as Dom
import Html exposing (Attribute, Html, button, div)
import Html.Attributes exposing (attribute, class, disabled, hidden, id, tabindex, type_)
import Html.Events
import Json.Decode as Decode
import Maybe.Extra
import Task


{-| Holds tabs interaction state.
-}
type Model
    = Model State


{-| Holds internal tabs state.
-}
type alias State =
    { id : String
    , selected : String
    }


{-| Describes messages handled by tabs.
-}
type Msg
    = FinishedFocus
    | PressedNavigationKey Int NavigationKey
    | Selected String


{-| Controls the direction in which tabs are arranged.
-}
type Orientation
    = Horizontal
    | Vertical


{-| Controls the visual treatment of a tab list.
-}
type Variant
    = Default
    | Line


{-| Describes one tab and its panel.
-}
type Tab msg
    = Tab
        { attributes : List (Attribute msg)
        , disabled : Bool
        , label : List (Html msg)
        , panel : Maybe (List (Html msg))
        , panelAttributes : List (Attribute msg)
        , value : String
        }


{-| Describes a complete tabs control.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , listAttributes : List (Attribute msg)
        , onValueChange : String -> msg
        , orientation : Orientation
        , tabs : List (Tab msg)
        , translate : Msg -> msg
        , variant : Variant
        }


{-| Describes keyboard navigation within a tab list.
-}
type NavigationKey
    = First
    | Last
    | Next
    | Previous


{-| Associates a tab with its position in the complete tab list.
-}
type alias IndexedTab msg =
    { index : Int
    , tab : Tab msg
    }


{-| Creates tabs state with a stable DOM identifier and selected value.
-}
init : String -> String -> Model
init tabsId selectedValue =
    Model
        { id = tabsId
        , selected = selectedValue
        }


{-| Returns the selected tab value.
-}
selected : Model -> String
selected (Model state) =
    state.selected


{-| Replaces the selected value without emitting a change callback.
-}
setSelected : String -> Model -> Model
setSelected value (Model state) =
    Model { state | selected = value }


{-| Creates an empty horizontal tabs configuration.
-}
new : (Msg -> msg) -> (String -> msg) -> Config msg
new translate onValueChange =
    Config
        { attributes = []
        , listAttributes = []
        , onValueChange = onValueChange
        , orientation = Horizontal
        , tabs = []
        , translate = translate
        , variant = Default
        }


{-| Creates an enabled tab with no panel content.
-}
newTab : String -> List (Html msg) -> Tab msg
newTab value label =
    Tab
        { attributes = []
        , disabled = False
        , label = label
        , panel = Nothing
        , panelAttributes = []
        , value = value
        }


{-| Adds native attributes to the tabs root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Adds native attributes to the tab list.
-}
withListAttributes : List (Attribute msg) -> Config msg -> Config msg
withListAttributes attributes (Config configuration) =
    Config
        { configuration
            | listAttributes = configuration.listAttributes ++ attributes
        }


{-| Sets the tab list orientation.
-}
withOrientation : Orientation -> Config msg -> Config msg
withOrientation orientation (Config configuration) =
    Config { configuration | orientation = orientation }


{-| Sets the tab list visual variant.
-}
withVariant : Variant -> Config msg -> Config msg
withVariant variant (Config configuration) =
    Config { configuration | variant = variant }


{-| Appends one tab to the control.
-}
addTab : Tab msg -> Config msg -> Config msg
addTab tab (Config configuration) =
    Config { configuration | tabs = configuration.tabs ++ [ tab ] }


{-| Adds native attributes to a tab trigger.
-}
withTabAttributes : List (Attribute msg) -> Tab msg -> Tab msg
withTabAttributes attributes (Tab tab) =
    Tab { tab | attributes = tab.attributes ++ attributes }


{-| Sets whether a tab can be selected.
-}
withTabDisabled : Bool -> Tab msg -> Tab msg
withTabDisabled isDisabled (Tab tab) =
    Tab { tab | disabled = isDisabled }


{-| Sets the content rendered by a tab panel.
-}
withPanel : List (Html msg) -> Tab msg -> Tab msg
withPanel panel (Tab tab) =
    Tab { tab | panel = Just panel }


{-| Adds native attributes to a tab panel.
-}
withPanelAttributes : List (Attribute msg) -> Tab msg -> Tab msg
withPanelAttributes attributes (Tab tab) =
    Tab { tab | panelAttributes = tab.panelAttributes ++ attributes }


{-| Applies an internal tabs event.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update (Config configuration) msg ((Model state) as model) =
    case msg of
        FinishedFocus ->
            ( model, Cmd.none )

        PressedNavigationKey index navigationKey ->
            case navigationTarget index navigationKey configuration.tabs of
                Just target ->
                    selectAndFocus configuration state target

                Nothing ->
                    ( model, Cmd.none )

        Selected value ->
            if selectable value configuration.tabs then
                ( Model { state | selected = value }
                , schedule (configuration.onValueChange value)
                )

            else
                ( model, Cmd.none )


{-| Renders tabs, their trigger list, and their panels.
-}
view : Model -> Config msg -> Html msg
view (Model state) ((Config configuration) as config) =
    let
        indexedTabs =
            List.indexedMap IndexedTab configuration.tabs
    in
    div
        ([ attribute "data-slot" "tabs"
         , attribute "data-orientation" (orientationName configuration.orientation)
         , orientationAttribute configuration.orientation
         , class "cn-tabs gap-2 group/tabs flex data-horizontal:flex-col"
         ]
            ++ configuration.attributes
        )
        (viewList state config indexedTabs
            :: List.filterMap (viewPanel state) indexedTabs
        )


{-| Renders the tab list.
-}
viewList : State -> Config msg -> List (IndexedTab msg) -> Html msg
viewList state ((Config configuration) as config) tabs =
    div
        ([ attribute "data-slot" "tabs-list"
         , attribute "data-variant" (variantName configuration.variant)
         , attribute "role" "tablist"
         , attribute "aria-orientation" (orientationName configuration.orientation)
         , class "cn-tabs-list rounded-lg p-[3px] group-data-horizontal/tabs:h-8 data-[variant=line]:rounded-none group/tabs-list inline-flex w-fit items-center justify-center text-muted-foreground group-data-vertical/tabs:h-fit group-data-vertical/tabs:flex-col"
         , class (variantClasses configuration.variant)
         ]
            ++ configuration.listAttributes
        )
        (List.map (viewTrigger state config) tabs)


{-| Renders one tab trigger.
-}
viewTrigger : State -> Config msg -> IndexedTab msg -> Html msg
viewTrigger state (Config configuration) indexed =
    let
        (Tab tab) =
            indexed.tab

        active =
            tab.value == state.selected
    in
    button
        ([ attribute "data-slot" "tabs-trigger"
         , attribute "data-orientation" (orientationName configuration.orientation)
         , attribute "role" "tab"
         , attribute "aria-selected" (boolString active)
         , id (triggerId state.id indexed.index)
         , tabindex
            (if active then
                0

             else
                -1
            )
         , type_ "button"
         , disabled tab.disabled
         , class triggerClasses
         , Html.Events.onClick (configuration.translate (Selected tab.value))
         , navigationAttribute configuration.translate configuration.orientation indexed.index
         ]
            ++ panelReferenceAttributes state.id indexed.index tab.panel
            ++ activeAttributes active
            ++ disabledAttributes tab.disabled
            ++ tab.attributes
        )
        tab.label


{-| Renders one tab panel.
-}
viewPanel : State -> IndexedTab msg -> Maybe (Html msg)
viewPanel state indexed =
    let
        (Tab tab) =
            indexed.tab

        active =
            tab.value == state.selected
    in
    tab.panel
        |> Maybe.map
            (\panel ->
                div
                    ([ attribute "data-slot" "tabs-content"
                     , attribute "role" "tabpanel"
                     , attribute "aria-labelledby" (triggerId state.id indexed.index)
                     , id (panelId state.id indexed.index)
                     , tabindex 0
                     , hidden (not active)
                     , class "cn-tabs-content text-sm flex-1 outline-none"
                     ]
                        ++ activeAttributes active
                        ++ tab.panelAttributes
                    )
                    panel
            )


{-| Handles tab-list navigation keys before their browser defaults.
-}
navigationAttribute : (Msg -> msg) -> Orientation -> Int -> Attribute msg
navigationAttribute translate orientation index =
    Html.Events.custom "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen (decodeNavigationKey orientation)
            |> Decode.map
                (\navigationKey ->
                    { message = translate (PressedNavigationKey index navigationKey)
                    , preventDefault = True
                    , stopPropagation = False
                    }
                )
        )


{-| Decodes navigation keys supported by an orientation.
-}
decodeNavigationKey : Orientation -> String -> Decode.Decoder NavigationKey
decodeNavigationKey orientation key =
    case ( orientation, key ) of
        ( Horizontal, "ArrowRight" ) ->
            Decode.succeed Next

        ( Horizontal, "ArrowLeft" ) ->
            Decode.succeed Previous

        ( Vertical, "ArrowDown" ) ->
            Decode.succeed Next

        ( Vertical, "ArrowUp" ) ->
            Decode.succeed Previous

        ( _, "Home" ) ->
            Decode.succeed First

        ( _, "End" ) ->
            Decode.succeed Last

        _ ->
            Decode.fail "Not a tabs navigation key"


{-| Returns the enabled tab targeted by a navigation key.
-}
navigationTarget : Int -> NavigationKey -> List (Tab msg) -> Maybe (IndexedTab msg)
navigationTarget index navigationKey tabs =
    let
        enabledTabs =
            tabs
                |> List.indexedMap IndexedTab
                |> List.filter (not << tabDisabled << .tab)
    in
    case navigationKey of
        First ->
            List.head enabledTabs

        Last ->
            enabledTabs |> List.reverse |> List.head

        Next ->
            adjacentTarget index enabledTabs

        Previous ->
            adjacentTarget index (List.reverse enabledTabs)


{-| Finds the next tab in a cyclic list.
-}
adjacentTarget : Int -> List (IndexedTab msg) -> Maybe (IndexedTab msg)
adjacentTarget index tabs =
    case tabs of
        [] ->
            Nothing

        first :: _ ->
            tabs
                |> dropThroughIndex index
                |> List.head
                |> Maybe.withDefault first
                |> Just


{-| Drops list entries through a specified tab index.
-}
dropThroughIndex : Int -> List (IndexedTab msg) -> List (IndexedTab msg)
dropThroughIndex index tabs =
    case tabs of
        [] ->
            []

        current :: remaining ->
            if current.index == index then
                remaining

            else
                dropThroughIndex index remaining


{-| Selects and focuses a keyboard navigation target.
-}
selectAndFocus : ConfigValues msg -> State -> IndexedTab msg -> ( Model, Cmd msg )
selectAndFocus configuration state target =
    let
        (Tab tab) =
            target.tab
    in
    ( Model { state | selected = tab.value }
    , Cmd.batch
        [ focus configuration.translate (triggerId state.id target.index)
        , schedule (configuration.onValueChange tab.value)
        ]
    )


{-| Names the record held by a tabs configuration for helper signatures.
-}
type alias ConfigValues msg =
    { attributes : List (Attribute msg)
    , listAttributes : List (Attribute msg)
    , onValueChange : String -> msg
    , orientation : Orientation
    , tabs : List (Tab msg)
    , translate : Msg -> msg
    , variant : Variant
    }


{-| Returns whether a value belongs to an enabled tab.
-}
selectable : String -> List (Tab msg) -> Bool
selectable value tabs =
    List.any
        (\(Tab tab) -> tab.value == value && not tab.disabled)
        tabs


{-| Returns whether a tab is disabled.
-}
tabDisabled : Tab msg -> Bool
tabDisabled (Tab tab) =
    tab.disabled


{-| Focuses a tab trigger after keyboard navigation.
-}
focus : (Msg -> msg) -> String -> Cmd msg
focus translate elementId =
    Dom.focus elementId
        |> Task.attempt (always (translate FinishedFocus))


{-| Schedules a caller-owned message after an internal transition.
-}
schedule : msg -> Cmd msg
schedule message =
    Task.perform identity (Task.succeed message)


{-| Connects a tab trigger to its panel when one is configured.
-}
panelReferenceAttributes : String -> Int -> Maybe content -> List (Attribute msg)
panelReferenceAttributes tabsId index panel =
    panel
        |> Maybe.map (always (attribute "aria-controls" (panelId tabsId index)))
        |> Maybe.Extra.toList


{-| Returns attributes representing an active or inactive primitive state.
-}
activeAttributes : Bool -> List (Attribute msg)
activeAttributes active =
    if active then
        [ attribute "data-active" "" ]

    else
        [ attribute "data-inactive" "" ]


{-| Returns the Base UI disabled data attribute when needed.
-}
disabledAttributes : Bool -> List (Attribute msg)
disabledAttributes isDisabled =
    if isDisabled then
        [ attribute "data-disabled" "" ]

    else
        []


{-| Returns the Base UI orientation marker.
-}
orientationAttribute : Orientation -> Attribute msg
orientationAttribute orientation =
    attribute ("data-" ++ orientationName orientation) ""


{-| Returns the serialized orientation name.
-}
orientationName : Orientation -> String
orientationName orientation =
    case orientation of
        Horizontal ->
            "horizontal"

        Vertical ->
            "vertical"


{-| Returns the serialized visual variant name.
-}
variantName : Variant -> String
variantName variant =
    case variant of
        Default ->
            "default"

        Line ->
            "line"


{-| Returns variant-specific list classes.
-}
variantClasses : Variant -> String
variantClasses variant =
    case variant of
        Default ->
            "cn-tabs-list-variant-default bg-muted"

        Line ->
            "cn-tabs-list-variant-line gap-1 bg-transparent"


{-| Returns the Nova trigger classes shared by every variant.
-}
triggerClasses : String
triggerClasses =
    "cn-tabs-trigger gap-1.5 rounded-md border border-transparent px-1.5 py-0.5 text-sm font-medium group-data-[variant=default]/tabs-list:data-active:shadow-sm group-data-[variant=line]/tabs-list:data-active:shadow-none [&_svg:not([class*='size-'])]:size-4 has-data-[icon=inline-end]:pr-1 has-data-[icon=inline-start]:pl-1 relative inline-flex h-[calc(100%-1px)] flex-1 items-center justify-center whitespace-nowrap text-foreground/60 transition-all group-data-vertical/tabs:w-full group-data-vertical/tabs:justify-start hover:text-foreground focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50 focus-visible:outline-1 focus-visible:outline-ring disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 dark:text-muted-foreground dark:hover:text-foreground [&_svg]:pointer-events-none [&_svg]:shrink-0 group-data-[variant=line]/tabs-list:bg-transparent group-data-[variant=line]/tabs-list:data-active:bg-transparent dark:group-data-[variant=line]/tabs-list:data-active:border-transparent dark:group-data-[variant=line]/tabs-list:data-active:bg-transparent data-active:bg-background data-active:text-foreground dark:data-active:border-input dark:data-active:bg-input/30 dark:data-active:text-foreground after:absolute after:bg-foreground after:opacity-0 after:transition-opacity group-data-horizontal/tabs:after:inset-x-0 group-data-horizontal/tabs:after:bottom-[-5px] group-data-horizontal/tabs:after:h-0.5 group-data-vertical/tabs:after:inset-y-0 group-data-vertical/tabs:after:-right-1 group-data-vertical/tabs:after:w-0.5 group-data-[variant=line]/tabs-list:data-active:after:opacity-100"


{-| Builds a stable tab trigger identifier.
-}
triggerId : String -> Int -> String
triggerId tabsId index =
    tabsId ++ "-trigger-" ++ String.fromInt index


{-| Builds a stable tab panel identifier.
-}
panelId : String -> Int -> String
panelId tabsId index =
    tabsId ++ "-panel-" ++ String.fromInt index


{-| Serializes a Boolean for ARIA attributes.
-}
boolString : Bool -> String
boolString value =
    if value then
        "true"

    else
        "false"
