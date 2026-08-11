module ChadCn.Sidebar exposing
    ( Config, Group, Item, MenuButton, MenuButtonSize(..), MenuButtonVariant(..), State(..)
    , new, withFooter, withHeader, withNavigationLabel, withRail, view
    , newGroup, addGroup, newItem, addConfiguredItem, addItem
    , withItemActive, withItemIcon
    , newMenuButton, withMenuButtonActive, withMenuButtonAttributes
    , withMenuButtonSize, withMenuButtonTooltip, withMenuButtonVariant
    , menu, menuItem, trigger, viewMenuButton, isExpanded, toggle
    )

{-| Provides reusable shadcn Base UI and Nova-style sidebar components.

@docs Config, Group, Item, MenuButton, MenuButtonSize, MenuButtonVariant, State
@docs new, withFooter, withHeader, withNavigationLabel, withRail, view
@docs newGroup, addGroup, newItem, addConfiguredItem, addItem
@docs withItemActive, withItemIcon
@docs newMenuButton, withMenuButtonActive, withMenuButtonAttributes
@docs withMenuButtonSize, withMenuButtonTooltip, withMenuButtonVariant
@docs menu, menuItem, trigger, viewMenuButton, isExpanded, toggle

-}

import ChadCn.Icon as Icon
import ChadCn.Tooltip as Tooltip
import Html exposing (Attribute, Html, aside, button, div, li, nav, p, span, text, ul)
import Html.Attributes exposing (attribute, class, classList, type_)
import Html.Attributes.Extra
import Html.Events exposing (onClick)
import Html.Extra
import Maybe.Extra


{-| Describes a sidebar and its contents.
-}
type Config msg
    = Config
        { footer : Maybe (Html msg)
        , groups : List (Group msg)
        , header : Maybe (Html msg)
        , navigationLabel : Maybe String
        , rail : Maybe msg
        }


{-| Describes a labeled collection of sidebar items.
-}
type Group msg
    = Group String (List (Item msg))


{-| Describes an interactive sidebar item.
-}
type Item msg
    = Item
        { active : Bool
        , icon : Maybe (Html msg)
        , label : String
        , onSelect : msg
        }


{-| Describes a sidebar menu button.
-}
type MenuButton msg
    = MenuButton
        { active : Bool
        , attributes : List (Attribute msg)
        , content : List (Html msg)
        , size : MenuButtonSize
        , tooltip : Maybe ( String, String )
        , variant : MenuButtonVariant
        }


{-| Describes a sidebar menu button size.
-}
type MenuButtonSize
    = DefaultSize
    | Small
    | Large


{-| Describes a sidebar menu button appearance.
-}
type MenuButtonVariant
    = DefaultVariant
    | Outline


{-| Describes the persistent desktop sidebar state.
-}
type State
    = Expanded
    | Collapsed


{-| Creates an empty sidebar configuration.
-}
new : Config msg
new =
    Config
        { footer = Nothing
        , groups = []
        , header = Nothing
        , navigationLabel = Nothing
        , rail = Nothing
        }


{-| Creates a sidebar item.
-}
newItem : String -> msg -> Item msg
newItem label onSelect =
    Item
        { active = False
        , icon = Nothing
        , label = label
        , onSelect = onSelect
        }


{-| Marks a sidebar item as active.
-}
withItemActive : Bool -> Item msg -> Item msg
withItemActive active (Item configuration) =
    Item { configuration | active = active }


{-| Adds an icon to a sidebar item.
-}
withItemIcon : Html msg -> Item msg -> Item msg
withItemIcon icon (Item configuration) =
    Item { configuration | icon = Just icon }


{-| Adds a configured item to a sidebar group.
-}
addConfiguredItem : Item msg -> Group msg -> Group msg
addConfiguredItem item (Group label items) =
    Group label (item :: items)


{-| Adds a text-only interactive item to a group.
-}
addItem : Bool -> msg -> String -> Group msg -> Group msg
addItem active onSelect label =
    newItem label onSelect
        |> withItemActive active
        |> addConfiguredItem


{-| Creates a sidebar menu button with arbitrary content.
-}
newMenuButton : List (Html msg) -> MenuButton msg
newMenuButton content =
    MenuButton
        { active = False
        , attributes = []
        , content = content
        , size = DefaultSize
        , tooltip = Nothing
        , variant = DefaultVariant
        }


{-| Marks a sidebar menu button as active.
-}
withMenuButtonActive : Bool -> MenuButton msg -> MenuButton msg
withMenuButtonActive active (MenuButton configuration) =
    MenuButton { configuration | active = active }


{-| Adds attributes to a sidebar menu button.
-}
withMenuButtonAttributes : List (Attribute msg) -> MenuButton msg -> MenuButton msg
withMenuButtonAttributes attributes (MenuButton configuration) =
    MenuButton { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets a sidebar menu button's size.
-}
withMenuButtonSize : MenuButtonSize -> MenuButton msg -> MenuButton msg
withMenuButtonSize size (MenuButton configuration) =
    MenuButton { configuration | size = size }


{-| Adds a tooltip shown while the sidebar is collapsed.
-}
withMenuButtonTooltip : String -> String -> MenuButton msg -> MenuButton msg
withMenuButtonTooltip tooltipId label (MenuButton configuration) =
    MenuButton { configuration | tooltip = Just ( tooltipId, label ) }


{-| Sets a sidebar menu button's appearance.
-}
withMenuButtonVariant : MenuButtonVariant -> MenuButton msg -> MenuButton msg
withMenuButtonVariant variant (MenuButton configuration) =
    MenuButton { configuration | variant = variant }


{-| Adds custom header content.
-}
withHeader : Html msg -> Config msg -> Config msg
withHeader sidebarHeader (Config configuration) =
    Config { configuration | header = Just sidebarHeader }


{-| Adds custom footer content.
-}
withFooter : Html msg -> Config msg -> Config msg
withFooter footer (Config configuration) =
    Config { configuration | footer = Just footer }


{-| Adds an accessible label to sidebar navigation.
-}
withNavigationLabel : String -> Config msg -> Config msg
withNavigationLabel label (Config configuration) =
    Config { configuration | navigationLabel = Just label }


{-| Adds a full-height rail that toggles the sidebar.
-}
withRail : msg -> Config msg -> Config msg
withRail onToggle (Config configuration) =
    Config { configuration | rail = Just onToggle }


{-| Creates an empty labeled group.
-}
newGroup : String -> Group msg
newGroup label =
    Group label []


{-| Adds a configured group to the sidebar.
-}
addGroup : Group msg -> Config msg -> Config msg
addGroup group (Config configuration) =
    Config { configuration | groups = group :: configuration.groups }


{-| Returns the other desktop sidebar state.
-}
toggle : State -> State
toggle state =
    case state of
        Expanded ->
            Collapsed

        Collapsed ->
            Expanded


{-| Returns whether the desktop sidebar is expanded.
-}
isExpanded : State -> Bool
isExpanded state =
    state == Expanded


{-| Renders a configured sidebar.
-}
view : State -> Config msg -> Html msg
view state (Config configuration) =
    aside
        [ attribute "data-slot" "sidebar"
        , attribute "data-sidebar" "sidebar"
        , attribute "data-state" (stateName state)
        , collapsibleAttribute state
        , class "border-sidebar-border bg-sidebar text-sidebar-foreground group group/sidebar relative border-b transition-[width] duration-200 ease-linear md:sticky md:top-0 md:flex md:h-screen md:shrink-0 md:flex-col md:border-r md:border-b-0"
        , classList
            [ ( "md:w-[var(--sidebar-width)]", state == Expanded )
            , ( "md:w-[var(--sidebar-width-icon)]", state == Collapsed )
            ]
        ]
        (viewHeader configuration.header
            ++ viewNavigation state configuration.navigationLabel configuration.groups
            ++ viewFooter configuration.footer
            ++ viewRail state configuration.rail
        )


{-| Renders a button that toggles the sidebar.
-}
trigger : msg -> List (Attribute msg) -> Html msg
trigger onToggle attributes =
    button
        ([ attribute "data-slot" "sidebar-trigger"
         , attribute "aria-label" "Toggle sidebar"
         , type_ "button"
         , class "hover:bg-accent hover:text-accent-foreground inline-flex size-8 items-center justify-center rounded-md outline-none focus-visible:ring-2"
         , onClick onToggle
         ]
            ++ attributes
        )
        [ Icon.render Icon.PanelLeft
        , span [ class "sr-only" ] [ text "Toggle sidebar" ]
        ]


{-| Renders optional sidebar footer content.
-}
viewFooter : Maybe (Html msg) -> List (Html msg)
viewFooter maybeFooter =
    maybeFooter
        |> Maybe.map
            (\footer ->
                div
                    [ attribute "data-slot" "sidebar-footer"
                    , attribute "data-sidebar" "footer"
                    , class "cn-sidebar-footer gap-2 p-2 flex flex-col"
                    ]
                    [ footer ]
            )
        |> Maybe.Extra.toList


{-| Renders optional sidebar header content.
-}
viewHeader : Maybe (Html msg) -> List (Html msg)
viewHeader maybeHeader =
    maybeHeader
        |> Maybe.map
            (\sidebarHeader ->
                div
                    [ attribute "data-slot" "sidebar-header"
                    , attribute "data-sidebar" "header"
                    , class "cn-sidebar-header gap-2 p-2 flex flex-col"
                    ]
                    [ sidebarHeader ]
            )
        |> Maybe.Extra.toList


{-| Renders a sidebar menu.
-}
menu : List (Html msg) -> Html msg
menu content =
    ul
        [ attribute "data-slot" "sidebar-menu"
        , attribute "data-sidebar" "menu"
        , class "cn-sidebar-menu gap-0 flex w-full min-w-0 flex-col"
        ]
        content


{-| Renders a sidebar menu item.
-}
menuItem : List (Html msg) -> Html msg
menuItem content =
    li
        [ attribute "data-slot" "sidebar-menu-item"
        , attribute "data-sidebar" "menu-item"
        , class "group/menu-item relative"
        ]
        content


{-| Renders a sidebar menu button.
-}
viewMenuButton : MenuButton msg -> Html msg
viewMenuButton (MenuButton configuration) =
    let
        viewButton extraAttributes =
            button
                ([ attribute "data-slot" "sidebar-menu-button"
                 , attribute "data-sidebar" "menu-button"
                 , attribute "data-size" (menuButtonSizeName configuration.size)
                 , type_ "button"
                 , class "cn-sidebar-menu-button ring-sidebar-ring hover:bg-sidebar-accent hover:text-sidebar-accent-foreground active:bg-sidebar-accent active:text-sidebar-accent-foreground data-active:bg-sidebar-accent data-active:text-sidebar-accent-foreground data-open:hover:bg-sidebar-accent data-open:hover:text-sidebar-accent-foreground gap-2 rounded-md p-2 text-left text-sm transition-[width,height,padding] group-has-data-[sidebar=menu-action]/menu-item:pr-8 md:group-data-[collapsible=icon]:size-8! md:group-data-[collapsible=icon]:p-2! focus-visible:ring-2 data-active:font-medium peer/menu-button group/menu-button flex w-full items-center overflow-hidden outline-hidden disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 [&_svg]:size-4 [&_svg]:shrink-0 [&>span:last-child]:truncate"
                 , class (menuButtonVariantClass configuration.variant)
                 , class (menuButtonSizeClass configuration.size)
                 , Html.Attributes.Extra.attributeIf configuration.active
                    (attribute "data-active" "true")
                 ]
                    ++ configuration.attributes
                    ++ extraAttributes
                )
                configuration.content
    in
    case configuration.tooltip of
        Just ( tooltipId, label ) ->
            let
                viewLabeledButton attributes =
                    viewButton (attribute "aria-label" label :: attributes)
            in
            Tooltip.new tooltipId viewLabeledButton [ text label ]
                |> Tooltip.withSide Tooltip.Right
                |> Tooltip.withContentAttributes
                    [ class "hidden md:group-data-[collapsible=icon]:block" ]
                |> Tooltip.view

        Nothing ->
            viewButton []


{-| Returns the class for a sidebar menu button size.
-}
menuButtonSizeClass : MenuButtonSize -> String
menuButtonSizeClass size =
    case size of
        DefaultSize ->
            "cn-sidebar-menu-button-size-default h-8 text-sm"

        Small ->
            "cn-sidebar-menu-button-size-sm h-7 text-xs"

        Large ->
            "cn-sidebar-menu-button-size-lg h-12 text-sm md:group-data-[collapsible=icon]:p-0!"


{-| Returns the attribute value for a sidebar menu button size.
-}
menuButtonSizeName : MenuButtonSize -> String
menuButtonSizeName size =
    case size of
        DefaultSize ->
            "default"

        Small ->
            "sm"

        Large ->
            "lg"


{-| Returns the class for a sidebar menu button appearance.
-}
menuButtonVariantClass : MenuButtonVariant -> String
menuButtonVariantClass variant =
    case variant of
        DefaultVariant ->
            "cn-sidebar-menu-button-variant-default hover:bg-sidebar-accent hover:text-sidebar-accent-foreground"

        Outline ->
            "cn-sidebar-menu-button-variant-outline bg-background hover:bg-sidebar-accent hover:text-sidebar-accent-foreground shadow-[0_0_0_1px_var(--sidebar-border)] hover:shadow-[0_0_0_1px_var(--sidebar-accent)]"


{-| Renders navigation when groups are configured.
-}
viewNavigation : State -> Maybe String -> List (Group msg) -> List (Html msg)
viewNavigation state maybeLabel groups =
    case groups of
        [] ->
            []

        _ ->
            let
                navigationAttributes =
                    [ attribute "data-slot" "sidebar-content"
                    , attribute "data-sidebar" "content"
                    , class "flex min-h-0 flex-1 flex-col gap-6 overflow-y-auto p-2 md:group-data-[collapsible=icon]:overflow-visible"
                    ]

                accessibleAttributes =
                    maybeLabel
                        |> Maybe.map (attribute "aria-label")
                        |> Maybe.Extra.toList
            in
            [ nav (navigationAttributes ++ accessibleAttributes)
                (List.indexedMap (viewGroup state) (List.reverse groups))
            ]


{-| Renders a configured sidebar group.
-}
viewGroup : State -> Int -> Group msg -> Html msg
viewGroup state groupIndex (Group label items) =
    div
        [ attribute "data-slot" "sidebar-group"
        , attribute "data-sidebar" "group"
        , class "relative flex w-full min-w-0 flex-col"
        ]
        [ p
            [ attribute "data-slot" "sidebar-group-label"
            , attribute "data-sidebar" "group-label"
            , class "h-8 px-2 text-xs leading-8 font-medium tracking-wide text-muted-foreground uppercase transition-[margin,opacity] md:group-data-[collapsible=icon]:-mt-8 md:group-data-[collapsible=icon]:opacity-0"
            ]
            [ text label ]
        , menu
            (List.indexedMap
                (viewItem state groupIndex)
                (List.reverse items)
            )
        ]


{-| Renders a configured sidebar item.
-}
viewItem : State -> Int -> Int -> Item msg -> Html msg
viewItem state groupIndex itemIndex (Item configuration) =
    let
        tooltipId =
            "sidebar-item-tooltip-"
                ++ String.fromInt groupIndex
                ++ "-"
                ++ String.fromInt itemIndex

        viewButton tooltipAttributes =
            button
                ([ type_ "button"
                 , attribute "aria-label" configuration.label
                 , onClick configuration.onSelect
                 , attribute "data-slot" "sidebar-menu-button"
                 , attribute "data-sidebar" "menu-button"
                 , class "cn-sidebar-menu-button ring-sidebar-ring hover:bg-sidebar-accent hover:text-sidebar-accent-foreground active:bg-sidebar-accent active:text-sidebar-accent-foreground data-active:bg-sidebar-accent data-active:text-sidebar-accent-foreground data-open:hover:bg-sidebar-accent data-open:hover:text-sidebar-accent-foreground gap-2 rounded-md p-2 text-left text-sm transition-[width,height,padding] group-has-data-[sidebar=menu-action]/menu-item:pr-8 md:group-data-[collapsible=icon]:size-8! md:group-data-[collapsible=icon]:p-2! focus-visible:ring-2 data-active:font-medium cn-sidebar-menu-button-size-default h-8 flex w-full items-center overflow-hidden outline-hidden [&_svg]:size-4 [&_svg]:shrink-0"
                 , Html.Attributes.Extra.attributeIf configuration.active
                    (attribute "aria-current" "page")
                 , Html.Attributes.Extra.attributeIf configuration.active
                    (attribute "data-active" "true")
                 ]
                    ++ tooltipAttributes
                )
                (Maybe.withDefault Html.Extra.nothing configuration.icon
                    :: [ span
                            [ classList
                                [ ( "md:hidden", state == Collapsed ) ]
                            ]
                            [ text configuration.label ]
                       ]
                )
    in
    menuItem
        [ Tooltip.new tooltipId viewButton [ text configuration.label ]
            |> Tooltip.withSide Tooltip.Right
            |> Tooltip.withContentAttributes
                [ class "hidden md:group-data-[collapsible=icon]:block" ]
            |> Tooltip.view
        ]


{-| Renders the optional sidebar rail.
-}
viewRail : State -> Maybe msg -> List (Html msg)
viewRail state maybeOnToggle =
    maybeOnToggle
        |> Maybe.map
            (\onToggle ->
                button
                    [ attribute "data-slot" "sidebar-rail"
                    , attribute "aria-label" "Toggle sidebar"
                    , attribute "title" "Toggle sidebar"
                    , type_ "button"
                    , onClick onToggle
                    , class "hover:after:bg-sidebar-border absolute inset-y-0 right-0 z-20 hidden w-4 translate-x-1/2 transition-all ease-linear after:absolute after:inset-y-0 after:left-1/2 after:w-px md:block"
                    , classList
                        [ ( "cursor-w-resize", state == Expanded )
                        , ( "cursor-e-resize", state == Collapsed )
                        ]
                    ]
                    []
            )
        |> Maybe.Extra.toList


{-| Returns the sidebar collapsible-state attribute.
-}
collapsibleAttribute : State -> Attribute msg
collapsibleAttribute state =
    attribute "data-collapsible"
        (case state of
            Expanded ->
                ""

            Collapsed ->
                "icon"
        )


{-| Returns the sidebar state attribute.
-}
stateName : State -> String
stateName state =
    case state of
        Expanded ->
            "expanded"

        Collapsed ->
            "collapsed"
