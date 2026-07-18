module ChadCn.Extra.Toolbar exposing
    ( Config
    , new
    , view
    , withAttributes
    , withEnd
    , withStart
    )

{-| Provides a reusable shadcn-style toolbar extension intended for extraction into a standalone package.

This component follows the toolbar composition used by shadcn blocks but is not
an upstream shadcn primitive.

-}

import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class)


{-| Describes toolbar layout and content.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , end : List (Html msg)
        , start : List (Html msg)
        }


{-| Creates an empty toolbar.
-}
new : Config msg
new =
    Config
        { attributes = []
        , end = []
        , start = []
        }


{-| Adds native attributes to the toolbar.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets controls rendered at the logical start of the toolbar.
-}
withStart : List (Html msg) -> Config msg -> Config msg
withStart content (Config configuration) =
    Config { configuration | start = content }


{-| Sets actions rendered at the logical end of the toolbar.
-}
withEnd : List (Html msg) -> Config msg -> Config msg
withEnd content (Config configuration) =
    Config { configuration | end = content }


{-| Renders the toolbar and its aligned content groups.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-slot" "toolbar"
         , class "flex items-center justify-between gap-2"
         ]
            ++ configuration.attributes
        )
        [ div
            [ attribute "data-slot" "toolbar-start"
            , class "flex min-w-0 flex-1 items-center gap-2"
            ]
            configuration.start
        , div
            [ attribute "data-slot" "toolbar-end"
            , class "ml-auto flex shrink-0 items-center gap-2"
            ]
            configuration.end
        ]
