module ChadCn.InputGroup exposing
    ( Alignment(..)
    , Config
    , new
    , view
    , withAddon
    , withAttributes
    , withButton
    )

{-| Provides a reusable input group component intended for extraction into a standalone package.
-}

import ChadCn.Button as Button
import ChadCn.Input as Input
import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class)


{-| Describes an input group and its addons.
-}
type Config msg
    = Config
        { addons : List (Addon msg)
        , attributes : List (Attribute msg)
        , input : Input.Config msg
        }


{-| Describes the visual position of an input addon.
-}
type Alignment
    = InlineStart
    | InlineEnd
    | BlockStart
    | BlockEnd


{-| Describes content attached to an input.
-}
type Addon msg
    = ContentAddon Alignment (Html msg)
    | ButtonAddon Alignment (Button.Config msg)


{-| Creates an input group around an input.
-}
new : Input.Config msg -> Config msg
new input =
    Config
        { addons = []
        , attributes = []
        , input = input
        }


{-| Adds arbitrary content beside the input.
-}
withAddon : Alignment -> Html msg -> Config msg -> Config msg
withAddon alignment content (Config configuration) =
    Config
        { configuration
            | addons = configuration.addons ++ [ ContentAddon alignment content ]
        }


{-| Adds native attributes to the input group.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Adds a button beside the input.
-}
withButton : Alignment -> Button.Config msg -> Config msg -> Config msg
withButton alignment button (Config configuration) =
    Config
        { configuration
            | addons = configuration.addons ++ [ ButtonAddon alignment button ]
        }


{-| Renders a configured input group.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-slot" "input-group"
         , attribute "role" "group"
         , class "group/input-group cn-input-group relative flex w-full min-w-0 items-center outline-none has-[>textarea]:h-auto"
         ]
            ++ configuration.attributes
        )
        (viewInput configuration.input :: List.map viewAddon configuration.addons)


{-| Renders the input with group-control styling.
-}
viewInput : Input.Config msg -> Html msg
viewInput input =
    input
        |> Input.asInputGroupControl
        |> Input.withAttributes
            [ attribute "data-slot" "input-group-control" ]
        |> Input.view


{-| Renders an input addon.
-}
viewAddon : Addon msg -> Html msg
viewAddon addon =
    case addon of
        ContentAddon alignment content ->
            viewAddonContainer alignment content

        ButtonAddon alignment button ->
            button
                |> Button.asInputGroupButton
                |> Button.withVariant Button.Ghost
                |> Button.view
                |> viewAddonContainer alignment


{-| Renders an addon container.
-}
viewAddonContainer : Alignment -> Html msg -> Html msg
viewAddonContainer alignment content =
    div
        [ attribute "data-align" (alignmentName alignment)
        , attribute "data-slot" "input-group-addon"
        , attribute "role" "group"
        , class "cn-input-group-addon flex cursor-text items-center justify-center select-none"
        , class (alignmentClasses alignment)
        ]
        [ content ]


{-| Returns the data attribute value for an addon alignment.
-}
alignmentName : Alignment -> String
alignmentName alignment =
    case alignment of
        InlineStart ->
            "inline-start"

        InlineEnd ->
            "inline-end"

        BlockStart ->
            "block-start"

        BlockEnd ->
            "block-end"


{-| Returns classes for an addon alignment.
-}
alignmentClasses : Alignment -> String
alignmentClasses alignment =
    case alignment of
        InlineStart ->
            "cn-input-group-addon-align-inline-start order-first"

        InlineEnd ->
            "cn-input-group-addon-align-inline-end order-last"

        BlockStart ->
            "cn-input-group-addon-align-block-start order-first w-full justify-start"

        BlockEnd ->
            "cn-input-group-addon-align-block-end order-last w-full justify-start"
