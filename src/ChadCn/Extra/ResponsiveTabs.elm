module ChadCn.Extra.ResponsiveTabs exposing
    ( Config, Model, Msg, Option, init, new
    , addOption, newOption, withOptionDisabled, withOptions
    , withAttributes, withSelectContent, withSelectTriggerAttributes
    , withTabContent, withTabsAttributes, withVariant
    , isOpen, selected, setSelected, subscriptions, update, view
    )

{-| Provides a responsive view selector composed from `ChadCn.Tabs` and `ChadCn.Select`.

This composition follows the responsive view selector used by shadcn blocks
but is not an upstream shadcn primitive. It renders a select in narrow
containers and tabs in wide containers while keeping both controls
synchronized.

@docs Config, Model, Msg, Option, init, new
@docs addOption, newOption, withOptionDisabled, withOptions
@docs withAttributes, withSelectContent, withSelectTriggerAttributes
@docs withTabContent, withTabsAttributes, withVariant
@docs isOpen, selected, setSelected, subscriptions, update, view

-}

import ChadCn.Select as Select
import ChadCn.Tabs as Tabs
import Html exposing (Attribute, Html, div, text)
import Html.Attributes exposing (attribute, class)
import Task


{-| Holds both responsive control models.
-}
type Model
    = Model
        { select : Select.Model
        , tabs : Tabs.Model
        }


{-| Describes messages handled by responsive tabs.
-}
type Msg
    = ChangedValue String
    | SelectMsg Select.Msg
    | TabsMsg Tabs.Msg


{-| Describes one value available in both responsive representations.
-}
type Option msg
    = Option
        { disabled : Bool
        , label : String
        , selectContent : List (Html msg)
        , tabContent : List (Html msg)
        , value : String
        }


{-| Describes a responsive tabs control.
-}
type Config msg
    = Config
        { ariaLabel : String
        , attributes : List (Attribute msg)
        , onValueChange : String -> msg
        , options : List (Option msg)
        , selectTriggerAttributes : List (Attribute msg)
        , tabsAttributes : List (Attribute msg)
        , translate : Msg -> msg
        , variant : Tabs.Variant
        }


{-| Creates synchronized tabs and select state.
-}
init : String -> String -> Model
init controlId selectedValue =
    Model
        { select = Select.init (controlId ++ "-select") (Just selectedValue)
        , tabs = Tabs.init (controlId ++ "-tabs") selectedValue
        }


{-| Returns the selected value.
-}
selected : Model -> String
selected (Model model) =
    Tabs.selected model.tabs


{-| Returns whether the narrow select popup is open.
-}
isOpen : Model -> Bool
isOpen (Model model) =
    Select.isOpen model.select


{-| Replaces the selected value without emitting a change callback.
-}
setSelected : String -> Model -> Model
setSelected value (Model model) =
    Model
        { select = Select.setSelected (Just value) model.select
        , tabs = Tabs.setSelected value model.tabs
        }


{-| Creates an empty responsive tabs configuration.
-}
new : (Msg -> msg) -> (String -> msg) -> String -> Config msg
new translate onValueChange ariaLabel =
    Config
        { ariaLabel = ariaLabel
        , attributes = []
        , onValueChange = onValueChange
        , options = []
        , selectTriggerAttributes = []
        , tabsAttributes = []
        , translate = translate
        , variant = Tabs.Default
        }


{-| Creates an enabled option with matching text in both representations.
-}
newOption : String -> String -> Option msg
newOption value label =
    Option
        { disabled = False
        , label = label
        , selectContent = [ text label ]
        , tabContent = [ text label ]
        , value = value
        }


{-| Adds native attributes to the responsive control wrapper.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Adds native attributes to the wide tabs root.
-}
withTabsAttributes : List (Attribute msg) -> Config msg -> Config msg
withTabsAttributes attributes (Config configuration) =
    Config
        { configuration
            | tabsAttributes = configuration.tabsAttributes ++ attributes
        }


{-| Adds native attributes to the narrow select trigger.
-}
withSelectTriggerAttributes : List (Attribute msg) -> Config msg -> Config msg
withSelectTriggerAttributes attributes (Config configuration) =
    Config
        { configuration
            | selectTriggerAttributes =
                configuration.selectTriggerAttributes ++ attributes
        }


{-| Sets the visual tabs variant.
-}
withVariant : Tabs.Variant -> Config msg -> Config msg
withVariant variant (Config configuration) =
    Config { configuration | variant = variant }


{-| Appends one option.
-}
addOption : Option msg -> Config msg -> Config msg
addOption option (Config configuration) =
    Config { configuration | options = configuration.options ++ [ option ] }


{-| Sets all available options.
-}
withOptions : List (Option msg) -> Config msg -> Config msg
withOptions options (Config configuration) =
    Config { configuration | options = options }


{-| Sets whether an option can be selected.
-}
withOptionDisabled : Bool -> Option msg -> Option msg
withOptionDisabled isDisabled (Option option) =
    Option { option | disabled = isDisabled }


{-| Replaces an option's wide tab content.
-}
withTabContent : List (Html msg) -> Option msg -> Option msg
withTabContent content (Option option) =
    Option { option | tabContent = content }


{-| Replaces an option's narrow select content.
-}
withSelectContent : List (Html msg) -> Option msg -> Option msg
withSelectContent content (Option option) =
    Option { option | selectContent = content }


{-| Applies a child control event and synchronizes completed value changes.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update ((Config configuration) as config) message ((Model model) as currentModel) =
    case message of
        ChangedValue value ->
            if selectable value configuration.options then
                ( setSelected value currentModel
                , schedule (configuration.onValueChange value)
                )

            else
                ( currentModel, Cmd.none )

        SelectMsg selectMessage ->
            let
                ( selectModel, command ) =
                    Select.update (selectConfig config) selectMessage model.select
            in
            ( Model { model | select = selectModel }, command )

        TabsMsg tabsMessage ->
            let
                ( tabsModel, command ) =
                    Tabs.update (tabsConfig config) tabsMessage model.tabs
            in
            ( Model { model | tabs = tabsModel }, command )


{-| Subscribes to interactions owned by the narrow select.
-}
subscriptions : Config msg -> Model -> Sub msg
subscriptions config (Model model) =
    Select.subscriptions (selectConfig config) model.select


{-| Renders a select in narrow containers and tabs in wide containers.
-}
view : Model -> Config msg -> Html msg
view (Model model) ((Config configuration) as config) =
    div
        ([ attribute "data-slot" "responsive-tabs"
         , class "@container/responsive-tabs w-full"
         ]
            ++ configuration.attributes
        )
        [ Select.view model.select (selectConfig config)
        , Tabs.view model.tabs (tabsConfig config)
        ]


{-| Builds the narrow select configuration.
-}
selectConfig : Config msg -> Select.Config msg
selectConfig (Config configuration) =
    Select.new
        (configuration.translate << SelectMsg)
        (configuration.translate << ChangedValue)
        |> Select.withAriaLabel configuration.ariaLabel
        |> Select.withSize Select.Small
        |> Select.withTriggerAttributes
            ([ class "@4xl/responsive-tabs:hidden" ]
                ++ configuration.selectTriggerAttributes
            )
        |> Select.withContent (List.map optionEntry configuration.options)


{-| Builds the wide tabs configuration.
-}
tabsConfig : Config msg -> Tabs.Config msg
tabsConfig (Config configuration) =
    List.foldl
        (\option tabs -> Tabs.addTab (optionTab option) tabs)
        (Tabs.new
            (configuration.translate << TabsMsg)
            (configuration.translate << ChangedValue)
            |> Tabs.withAttributes
                ([ class "hidden @4xl/responsive-tabs:flex" ]
                    ++ configuration.tabsAttributes
                )
            |> Tabs.withVariant configuration.variant
        )
        configuration.options


{-| Converts one responsive option to a select entry.
-}
optionEntry : Option msg -> Select.Entry msg
optionEntry (Option option) =
    Select.newItem option.value option.label
        |> Select.withItemContent option.selectContent
        |> Select.withItemDisabled option.disabled
        |> Select.item


{-| Converts one responsive option to a tab.
-}
optionTab : Option msg -> Tabs.Tab msg
optionTab (Option option) =
    Tabs.newTab option.value option.tabContent
        |> Tabs.withTabDisabled option.disabled


{-| Returns whether a value belongs to an enabled option.
-}
selectable : String -> List (Option msg) -> Bool
selectable value options =
    List.any
        (\(Option option) -> option.value == value && not option.disabled)
        options


{-| Schedules a caller-owned message after an internal transition.
-}
schedule : msg -> Cmd msg
schedule message =
    Task.succeed message
        |> Task.perform identity
