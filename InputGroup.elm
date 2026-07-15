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
import Html exposing (Html, div)
import Html.Attributes exposing (Attribute, attribute, class)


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
         , class "group/input-group relative flex w-full items-center rounded-md border border-input shadow-xs transition-[color,box-shadow] outline-none dark:bg-input/30"
         , class "h-9 min-w-0 has-[>textarea]:h-auto"
         , class "has-[>[data-align=inline-start]]:[&>input]:pl-2 has-[>[data-align=inline-end]]:[&>input]:pr-2"
         , class "has-[>[data-align=block-start]]:h-auto has-[>[data-align=block-start]]:flex-col has-[>[data-align=block-start]]:[&>input]:pb-3 has-[>[data-align=block-end]]:h-auto has-[>[data-align=block-end]]:flex-col has-[>[data-align=block-end]]:[&>input]:pt-3"
         , class "has-[[data-slot=input-group-control]:focus-visible]:border-ring has-[[data-slot=input-group-control]:focus-visible]:ring-[3px] has-[[data-slot=input-group-control]:focus-visible]:ring-ring/50"
         , class "has-[[data-slot][aria-invalid=true]]:border-destructive has-[[data-slot][aria-invalid=true]]:ring-destructive/20 dark:has-[[data-slot][aria-invalid=true]]:ring-destructive/40"
         ]
            ++ configuration.attributes
        )
        (viewInput configuration.input :: List.map viewAddon configuration.addons)


{-| Renders the input with group-control styling.
-}
viewInput : Input.Config msg -> Html msg
viewInput input =
    input
        |> Input.withAttributes
            [ attribute "data-slot" "input-group-control"
            , class "flex-1 rounded-none border-0 bg-transparent shadow-none focus-visible:ring-0 dark:bg-transparent"
            ]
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
                |> Button.withVariant Button.Ghost
                |> Button.withAttributes
                    [ attribute "data-size" "xs"
                    , class "flex items-center gap-2 text-sm shadow-none"
                    , class "h-6 gap-1 rounded-[calc(var(--radius)-5px)] px-2 has-[>svg]:px-2 [&>svg:not([class*='size-'])]:size-3.5"
                    ]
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
        , class "flex h-auto cursor-text items-center justify-center gap-2 py-1.5 text-sm font-medium text-muted-foreground select-none group-data-[disabled=true]/input-group:opacity-50 [&>kbd]:rounded-[calc(var(--radius)-5px)] [&>svg:not([class*='size-'])]:size-4"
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
            "order-first pl-3 has-[>button]:ml-[-0.45rem] has-[>kbd]:ml-[-0.35rem]"

        InlineEnd ->
            "order-last pr-3 has-[>button]:mr-[-0.45rem] has-[>kbd]:mr-[-0.35rem]"

        BlockStart ->
            "order-first w-full justify-start px-3 pt-3 group-has-[>input]/input-group:pt-2.5 [.border-b]:pb-3"

        BlockEnd ->
            "order-last w-full justify-start px-3 pb-3 group-has-[>input]/input-group:pb-2.5 [.border-t]:pt-3"
