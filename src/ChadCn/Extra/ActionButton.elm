module ChadCn.Extra.ActionButton exposing
    ( Config
    , new
    , view
    , withAttributes
    , withDisabled
    , withOnClick
    )

{-| Provides a responsive shadcn-style action button extension intended for extraction into a standalone package.

This component follows the icon-and-label action used by shadcn blocks but is
not an upstream shadcn primitive.

-}

import ChadCn.Button as Button
import ChadCn.Icon as Icon exposing (Icon)
import Html exposing (Attribute, Html, span, text)
import Html.Attributes exposing (attribute, class)


{-| Describes a responsive action button.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , disabled : Bool
        , icon : Icon
        , label : String
        , onClick : Maybe msg
        }


{-| Creates an enabled action button with no click message.
-}
new : Icon -> String -> Config msg
new icon label =
    Config
        { attributes = []
        , disabled = False
        , icon = icon
        , label = label
        , onClick = Nothing
        }


{-| Adds native attributes to the button.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets whether the button accepts interaction.
-}
withDisabled : Bool -> Config msg -> Config msg
withDisabled isDisabled (Config configuration) =
    Config { configuration | disabled = isDisabled }


{-| Sets the message emitted when the button is clicked.
-}
withOnClick : msg -> Config msg -> Config msg
withOnClick message (Config configuration) =
    Config { configuration | onClick = Just message }


{-| Renders a small outline button whose label collapses on narrow screens.
-}
view : Config msg -> Html msg
view (Config configuration) =
    Button.new
        [ Icon.renderWith
            [ attribute "data-icon" "inline-start" ]
            configuration.icon
        , span [ class "hidden lg:inline" ] [ text configuration.label ]
        ]
        |> Button.withAttributes
            ([ attribute "aria-label" configuration.label ]
                ++ configuration.attributes
            )
        |> Button.withDisabled configuration.disabled
        |> Button.withSize Button.Small
        |> Button.withVariant Button.Outline
        |> withOptionalClick configuration.onClick
        |> Button.view


{-| Applies an optional click message to a button configuration.
-}
withOptionalClick : Maybe msg -> Button.Config msg -> Button.Config msg
withOptionalClick message config =
    case message of
        Just clickMessage ->
            Button.withOnClick clickMessage config

        Nothing ->
            config
