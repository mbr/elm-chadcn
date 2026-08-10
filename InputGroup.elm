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
         , class "group/input-group cn-input-group border-input dark:bg-input/30 has-[[data-slot=input-group-control]:focus-visible]:border-ring has-[[data-slot=input-group-control]:focus-visible]:ring-ring/50 has-[[data-slot][aria-invalid=true]]:ring-destructive/20 has-[[data-slot][aria-invalid=true]]:border-destructive dark:has-[[data-slot][aria-invalid=true]]:ring-destructive/40 has-disabled:bg-input/50 dark:has-disabled:bg-input/80 h-8 rounded-lg border transition-colors in-data-[slot=combobox-content]:focus-within:border-inherit in-data-[slot=combobox-content]:focus-within:ring-0 has-disabled:opacity-50 has-[[data-slot=input-group-control]:focus-visible]:ring-3 has-[[data-slot][aria-invalid=true]]:ring-3 has-[>[data-align=block-end]]:h-auto has-[>[data-align=block-end]]:flex-col has-[>[data-align=block-start]]:h-auto has-[>[data-align=block-start]]:flex-col has-[>[data-align=block-end]]:[&>input]:pt-3 has-[>[data-align=block-start]]:[&>input]:pb-3 has-[>[data-align=inline-end]]:[&>input]:pr-1.5 has-[>[data-align=inline-start]]:[&>input]:pl-1.5 relative flex w-full min-w-0 items-center outline-none has-[>textarea]:h-auto"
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
        , class "cn-input-group-addon text-muted-foreground h-auto gap-2 py-1.5 text-sm font-medium group-data-[disabled=true]/input-group:opacity-50 [&>kbd]:rounded-[calc(var(--radius)-5px)] [&>svg:not([class*='size-'])]:size-4 flex cursor-text items-center justify-center select-none"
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
            "cn-input-group-addon-align-inline-start pl-2 has-[>button]:ml-[-0.3rem] has-[>kbd]:ml-[-0.15rem] order-first"

        InlineEnd ->
            "cn-input-group-addon-align-inline-end pr-2 has-[>button]:mr-[-0.3rem] has-[>kbd]:mr-[-0.15rem] order-last"

        BlockStart ->
            "cn-input-group-addon-align-block-start px-2.5 pt-2 group-has-[>input]/input-group:pt-2 [.border-b]:pb-2 order-first w-full justify-start"

        BlockEnd ->
            "cn-input-group-addon-align-block-end px-2.5 pb-2 group-has-[>input]/input-group:pb-2 [.border-t]:pt-2 order-last w-full justify-start"
