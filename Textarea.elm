module ChadCn.Textarea exposing
    ( Config
    , new
    , view
    , withAriaLabel
    , withAttributes
    , withDisabled
    , withInvalid
    , withOnInput
    , withPlaceholder
    , withValue
    )

{-| Provides a reusable textarea component intended for extraction into a standalone package.

Ports the shadcn Base UI textarea using the Nova style.

-}

import Html exposing (Attribute, Html, textarea)
import Html.Attributes exposing (attribute, class, disabled, placeholder, value)
import Html.Events exposing (onInput)


{-| Describes a textarea and its behavior.
-}
type Config msg
    = Config
        { ariaLabel : Maybe String
        , attributes : List (Attribute msg)
        , disabled : Bool
        , invalid : Bool
        , onInput : Maybe (String -> msg)
        , placeholder : Maybe String
        , value : Maybe String
        }


{-| Creates an uncontrolled textarea.
-}
new : Config msg
new =
    Config
        { ariaLabel = Nothing
        , attributes = []
        , disabled = False
        , invalid = False
        , onInput = Nothing
        , placeholder = Nothing
        , value = Nothing
        }


{-| Sets the textarea's accessible label.
-}
withAriaLabel : String -> Config msg -> Config msg
withAriaLabel ariaLabel (Config configuration) =
    Config { configuration | ariaLabel = Just ariaLabel }


{-| Adds native attributes to the textarea.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets whether the textarea is disabled.
-}
withDisabled : Bool -> Config msg -> Config msg
withDisabled isDisabled (Config configuration) =
    Config { configuration | disabled = isDisabled }


{-| Sets whether the textarea is invalid.
-}
withInvalid : Bool -> Config msg -> Config msg
withInvalid invalid (Config configuration) =
    Config { configuration | invalid = invalid }


{-| Sets the message created when the textarea value changes.
-}
withOnInput : (String -> msg) -> Config msg -> Config msg
withOnInput toMessage (Config configuration) =
    Config { configuration | onInput = Just toMessage }


{-| Sets the textarea placeholder.
-}
withPlaceholder : String -> Config msg -> Config msg
withPlaceholder textareaPlaceholder (Config configuration) =
    Config { configuration | placeholder = Just textareaPlaceholder }


{-| Sets the controlled textarea value.
-}
withValue : String -> Config msg -> Config msg
withValue textareaValue (Config configuration) =
    Config { configuration | value = Just textareaValue }


{-| Renders a configured textarea.
-}
view : Config msg -> Html msg
view (Config configuration) =
    textarea
        ([ attribute "data-slot" "textarea"
         , class "cn-textarea border-input dark:bg-input/30 focus-visible:border-ring focus-visible:ring-ring/50 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive dark:aria-invalid:border-destructive/50 disabled:bg-input/50 dark:disabled:bg-input/80 rounded-lg border bg-transparent px-2.5 py-2 text-base transition-colors focus-visible:ring-3 aria-invalid:ring-3 md:text-sm flex field-sizing-content min-h-16 w-full outline-none placeholder:text-muted-foreground disabled:cursor-not-allowed disabled:opacity-50"
         , disabled configuration.disabled
         ]
            ++ ariaLabelAttributes configuration.ariaLabel
            ++ invalidAttributes configuration.invalid
            ++ onInputAttributes configuration.onInput
            ++ placeholderAttributes configuration.placeholder
            ++ valueAttributes configuration.value
            ++ configuration.attributes
        )
        []


{-| Returns attributes for an optional accessible label.
-}
ariaLabelAttributes : Maybe String -> List (Attribute msg)
ariaLabelAttributes ariaLabel =
    case ariaLabel of
        Just label ->
            [ attribute "aria-label" label ]

        Nothing ->
            []


{-| Returns attributes for an invalid textarea.
-}
invalidAttributes : Bool -> List (Attribute msg)
invalidAttributes invalid =
    if invalid then
        [ attribute "aria-invalid" "true" ]

    else
        []


{-| Returns attributes for an optional input message.
-}
onInputAttributes : Maybe (String -> msg) -> List (Attribute msg)
onInputAttributes toMessage =
    case toMessage of
        Just message ->
            [ onInput message ]

        Nothing ->
            []


{-| Returns attributes for an optional placeholder.
-}
placeholderAttributes : Maybe String -> List (Attribute msg)
placeholderAttributes textareaPlaceholder =
    case textareaPlaceholder of
        Just placeholderValue ->
            [ placeholder placeholderValue ]

        Nothing ->
            []


{-| Returns attributes for an optional value.
-}
valueAttributes : Maybe String -> List (Attribute msg)
valueAttributes textareaValue =
    case textareaValue of
        Just currentValue ->
            [ value currentValue ]

        Nothing ->
            []
