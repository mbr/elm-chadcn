module ChadCn.Tooltip exposing (Config, Side(..), new, withContentAttributes, withSide, view)

{-| Provides a tooltip.

The implementation follows the shadcn Base UI structure and Nova defaults.

@docs Config, Side, new, withContentAttributes, withSide, view

-}

import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class, id)


{-| Describes tooltip placement relative to its trigger.
-}
type Side
    = Top
    | Right
    | Bottom
    | Left


{-| Describes tooltip content and its composed trigger.
-}
type Config msg
    = Config
        { content : List (Html msg)
        , contentAttributes : List (Attribute msg)
        , id : String
        , side : Side
        , trigger : List (Attribute msg) -> Html msg
        }


{-| Creates a tooltip with a stable identifier and composed trigger.
-}
new : String -> (List (Attribute msg) -> Html msg) -> List (Html msg) -> Config msg
new tooltipId trigger content =
    Config
        { content = content
        , contentAttributes = []
        , id = tooltipId
        , side = Top
        , trigger = trigger
        }


{-| Sets the tooltip placement.
-}
withSide : Side -> Config msg -> Config msg
withSide side (Config configuration) =
    Config { configuration | side = side }


{-| Adds attributes to the tooltip content.
-}
withContentAttributes : List (Attribute msg) -> Config msg -> Config msg
withContentAttributes attributes (Config configuration) =
    Config
        { configuration
            | contentAttributes = configuration.contentAttributes ++ attributes
        }


{-| Renders a tooltip around its composed trigger.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        [ attribute "data-slot" "tooltip"
        , class "group/tooltip relative"
        ]
        [ configuration.trigger
            [ attribute "aria-describedby" configuration.id ]
        , div
            ([ id configuration.id
             , attribute "data-slot" "tooltip-content"
             , attribute "data-side" (sideName configuration.side)
             , attribute "role" "tooltip"
             , class "bg-primary text-primary-foreground pointer-events-none invisible absolute z-50 w-max max-w-xs rounded-md px-3 py-1.5 text-xs opacity-0 shadow-md transition-opacity group-focus-within/tooltip:visible group-focus-within/tooltip:opacity-100 group-hover/tooltip:visible group-hover/tooltip:opacity-100"
             , class (sideClass configuration.side)
             ]
                ++ configuration.contentAttributes
            )
            configuration.content
        ]


{-| Returns tooltip positioning classes.
-}
sideClass : Side -> String
sideClass side =
    case side of
        Top ->
            "bottom-full left-1/2 mb-2 -translate-x-1/2"

        Right ->
            "top-1/2 left-full ml-2 -translate-y-1/2"

        Bottom ->
            "top-full left-1/2 mt-2 -translate-x-1/2"

        Left ->
            "top-1/2 right-full mr-2 -translate-y-1/2"


{-| Returns the tooltip side attribute.
-}
sideName : Side -> String
sideName side =
    case side of
        Top ->
            "top"

        Right ->
            "right"

        Bottom ->
            "bottom"

        Left ->
            "left"
