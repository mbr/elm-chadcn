module ChadCn.Sidebar exposing
    ( Config
    , Group
    , MenuButton
    , MenuButtonSize(..)
    , MenuButtonVariant(..)
    , addGroup
    , addItem
    , menu
    , menuItem
    , new
    , newGroup
    , newMenuButton
    , view
    , viewMenuButton
    , withFooter
    , withHeader
    , withMenuButtonActive
    , withMenuButtonAttributes
    , withMenuButtonSize
    , withMenuButtonVariant
    , withNavigationLabel
    )

{-| Provides reusable sidebar components intended for extraction into a standalone package.
-}

import Html exposing (Attribute, Html, aside, button, div, li, nav, p, text, ul)
import Html.Attributes exposing (attribute, class, type_)
import Html.Events exposing (onClick)


{-| Describes a sidebar and its contents.
-}
type Config msg
    = Config
        { footer : Maybe (Html msg)
        , groups : List (Group msg)
        , header : Maybe (Html msg)
        , navigationLabel : Maybe String
        }


{-| Describes a labeled collection of sidebar items.
-}
type Group msg
    = Group String (List (Item msg))


{-| Describes an interactive sidebar item.
-}
type Item msg
    = Item Bool msg String


{-| Describes a sidebar menu button.
-}
type MenuButton msg
    = MenuButton
        { active : Bool
        , attributes : List (Attribute msg)
        , content : List (Html msg)
        , size : MenuButtonSize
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


{-| Creates an empty sidebar configuration.
-}
new : Config msg
new =
    Config
        { footer = Nothing
        , groups = []
        , header = Nothing
        , navigationLabel = Nothing
        }


{-| Adds custom footer content.
-}
withFooter : Html msg -> Config msg -> Config msg
withFooter footer (Config configuration) =
    Config { configuration | footer = Just footer }


{-| Creates a sidebar menu button with arbitrary content.
-}
newMenuButton : List (Html msg) -> MenuButton msg
newMenuButton content =
    MenuButton
        { active = False
        , attributes = []
        , content = content
        , size = DefaultSize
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


{-| Adds an accessible label to sidebar navigation.
-}
withNavigationLabel : String -> Config msg -> Config msg
withNavigationLabel label (Config configuration) =
    Config { configuration | navigationLabel = Just label }


{-| Creates an empty labeled group.
-}
newGroup : String -> Group msg
newGroup label =
    Group label []


{-| Adds an interactive item to a group.
-}
addItem : Bool -> msg -> String -> Group msg -> Group msg
addItem active clickMessage label (Group groupLabel items) =
    Group groupLabel (Item active clickMessage label :: items)


{-| Adds a configured group to the sidebar.
-}
addGroup : Group msg -> Config msg -> Config msg
addGroup group (Config configuration) =
    Config { configuration | groups = group :: configuration.groups }


{-| Renders a configured sidebar.
-}
view : Config msg -> Html msg
view (Config configuration) =
    aside
        [ class "border-sidebar-border bg-sidebar text-sidebar-foreground border-b md:sticky md:top-0 md:flex md:h-screen md:w-64 md:shrink-0 md:flex-col md:border-r md:border-b-0" ]
        (viewHeader configuration.header
            ++ viewNavigation configuration.navigationLabel configuration.groups
            ++ viewFooter configuration.footer
        )


{-| Renders optional sidebar footer content.
-}
viewFooter : Maybe (Html msg) -> List (Html msg)
viewFooter maybeFooter =
    case maybeFooter of
        Just footer ->
            [ div
                [ attribute "data-slot" "sidebar-footer"
                , attribute "data-sidebar" "footer"
                , class "cn-sidebar-footer flex flex-col"
                ]
                [ footer ]
            ]

        Nothing ->
            []


{-| Renders optional sidebar header content.
-}
viewHeader : Maybe (Html msg) -> List (Html msg)
viewHeader maybeHeader =
    case maybeHeader of
        Just sidebarHeader ->
            [ div
                [ attribute "data-slot" "sidebar-header"
                , attribute "data-sidebar" "header"
                , class "cn-sidebar-header flex flex-col"
                ]
                [ sidebarHeader ]
            ]

        Nothing ->
            []


{-| Renders a sidebar menu.
-}
menu : List (Html msg) -> Html msg
menu content =
    ul
        [ attribute "data-slot" "sidebar-menu"
        , attribute "data-sidebar" "menu"
        , class "cn-sidebar-menu flex w-full min-w-0 flex-col"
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
    button
        ([ attribute "data-slot" "sidebar-menu-button"
         , attribute "data-sidebar" "menu-button"
         , attribute "data-size" (menuButtonSizeName configuration.size)
         , type_ "button"
         , class "cn-sidebar-menu-button peer/menu-button group/menu-button flex w-full items-center overflow-hidden outline-hidden disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 [&_svg]:size-4 [&_svg]:shrink-0 [&>span:last-child]:truncate"
         , class (menuButtonVariantClass configuration.variant)
         , class (menuButtonSizeClass configuration.size)
         ]
            ++ menuButtonActiveAttributes configuration.active
            ++ configuration.attributes
        )
        configuration.content


{-| Returns active-state attributes for a sidebar menu button.
-}
menuButtonActiveAttributes : Bool -> List (Attribute msg)
menuButtonActiveAttributes active =
    if active then
        [ attribute "data-active" "true" ]

    else
        []


{-| Returns the class for a sidebar menu button size.
-}
menuButtonSizeClass : MenuButtonSize -> String
menuButtonSizeClass size =
    case size of
        DefaultSize ->
            "cn-sidebar-menu-button-size-default"

        Small ->
            "cn-sidebar-menu-button-size-sm"

        Large ->
            "cn-sidebar-menu-button-size-lg"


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
            "cn-sidebar-menu-button-variant-default"

        Outline ->
            "cn-sidebar-menu-button-variant-outline"


{-| Renders navigation when groups are configured.
-}
viewNavigation : Maybe String -> List (Group msg) -> List (Html msg)
viewNavigation maybeLabel groups =
    case groups of
        [] ->
            []

        _ ->
            let
                attributes =
                    case maybeLabel of
                        Just label ->
                            [ attribute "aria-label" label
                            , class "space-y-6 p-3 md:flex-1 md:overflow-y-auto"
                            ]

                        Nothing ->
                            [ class "space-y-6 p-3 md:flex-1 md:overflow-y-auto" ]
            in
            [ nav attributes
                (List.map viewGroup (List.reverse groups))
            ]


{-| Renders a configured sidebar group.
-}
viewGroup : Group msg -> Html msg
viewGroup (Group label items) =
    div [ class "space-y-1" ]
        (p [ class "px-2 pb-1 text-xs font-medium tracking-wide text-muted-foreground uppercase" ]
            [ text label ]
            :: List.map viewItem (List.reverse items)
        )


{-| Renders a configured sidebar item.
-}
viewItem : Item msg -> Html msg
viewItem (Item active clickMessage label) =
    let
        stateAttributes =
            if active then
                [ attribute "aria-current" "page" ]

            else
                []

        stateClasses =
            if active then
                "bg-sidebar-accent text-sidebar-accent-foreground font-medium"

            else
                "text-sidebar-foreground hover:bg-sidebar-accent hover:text-sidebar-accent-foreground"
    in
    button
        ([ type_ "button"
         , onClick clickMessage
         , class "block w-full cursor-pointer rounded-md px-2 py-2 text-left text-sm transition-colors"
         , class stateClasses
         ]
            ++ stateAttributes
        )
        [ text label ]
