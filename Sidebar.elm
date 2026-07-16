module ChadCn.Sidebar exposing
    ( Config
    , Group
    , addGroup
    , addItem
    , new
    , newGroup
    , view
    , withFooter
    , withHeader
    , withNavigationLabel
    )

{-| Provides reusable sidebar components intended for extraction into a standalone package.
-}

import Html exposing (Html, aside, button, div, header, nav, p, text)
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
            [ header [ class "border-sidebar-border border-b px-5 py-4" ]
                [ sidebarHeader ]
            ]

        Nothing ->
            []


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
