module ChadCn.Input exposing
    ( Config
    , InputType(..)
    , asInputGroupControl
    , new
    , view
    , withAttributes
    , withDisabled
    , withInvalid
    , withOnInput
    , withPlaceholder
    , withType
    , withValue
    )

{-| Provides a reusable input component intended for extraction into a standalone package.
-}

import Html exposing (Attribute, Html)
import Html.Attributes exposing (attribute, class, disabled, placeholder, type_, value)
import Html.Events exposing (onInput)


{-| Describes an input and its behavior.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , disabled : Bool
        , inputType : Maybe InputType
        , invalid : Bool
        , onInput : Maybe (String -> msg)
        , placeholder : Maybe String
        , presentation : Presentation
        , value : Maybe String
        }


{-| Describes the data accepted by an input.
-}
type InputType
    = Email
    | File
    | Number
    | Password
    | Search
    | Text
    | Url


{-| Describes the context in which an input is rendered.
-}
type Presentation
    = Standalone
    | InputGroupControl


{-| Creates an uncontrolled text input.
-}
new : Config msg
new =
    Config
        { attributes = []
        , disabled = False
        , inputType = Nothing
        , invalid = False
        , onInput = Nothing
        , placeholder = Nothing
        , presentation = Standalone
        , value = Nothing
        }


{-| Applies input-group control defaults.
-}
asInputGroupControl : Config msg -> Config msg
asInputGroupControl (Config configuration) =
    Config { configuration | presentation = InputGroupControl }


{-| Adds native attributes to the input.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets whether the input is disabled.
-}
withDisabled : Bool -> Config msg -> Config msg
withDisabled isDisabled (Config configuration) =
    Config { configuration | disabled = isDisabled }


{-| Sets whether the input is invalid.
-}
withInvalid : Bool -> Config msg -> Config msg
withInvalid invalid (Config configuration) =
    Config { configuration | invalid = invalid }


{-| Sets the message created when the input value changes.
-}
withOnInput : (String -> msg) -> Config msg -> Config msg
withOnInput toMessage (Config configuration) =
    Config { configuration | onInput = Just toMessage }


{-| Sets the input placeholder.
-}
withPlaceholder : String -> Config msg -> Config msg
withPlaceholder inputPlaceholder (Config configuration) =
    Config { configuration | placeholder = Just inputPlaceholder }


{-| Sets the accepted input data type.
-}
withType : InputType -> Config msg -> Config msg
withType inputType (Config configuration) =
    Config { configuration | inputType = Just inputType }


{-| Sets the controlled input value.
-}
withValue : String -> Config msg -> Config msg
withValue inputValue (Config configuration) =
    Config { configuration | value = Just inputValue }


{-| Renders a configured input.
-}
view : Config msg -> Html msg
view (Config configuration) =
    Html.input
        ([ attribute "data-slot" "input"
         , class (baseClasses configuration.presentation)
         , class (focusClasses configuration.presentation)
         , class "aria-invalid:border-destructive aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40"
         , disabled configuration.disabled
         ]
            ++ inputTypeAttributes configuration.inputType
            ++ invalidAttributes configuration.invalid
            ++ onInputAttributes configuration.onInput
            ++ placeholderAttributes configuration.placeholder
            ++ valueAttributes configuration.value
            ++ configuration.attributes
        )
        []


{-| Returns base classes for the rendering context.
-}
baseClasses : Presentation -> String
baseClasses presentation =
    case presentation of
        Standalone ->
            "h-9 w-full min-w-0 rounded-md border border-input bg-transparent px-3 py-1 text-base shadow-xs transition-[color,box-shadow] outline-none selection:bg-primary selection:text-primary-foreground file:inline-flex file:h-7 file:border-0 file:bg-transparent file:text-sm file:font-medium file:text-foreground placeholder:text-muted-foreground disabled:pointer-events-none disabled:cursor-not-allowed disabled:opacity-50 md:text-sm dark:bg-input/30"

        InputGroupControl ->
            "h-9 w-full min-w-0 flex-1 rounded-none border-0 border-input bg-transparent px-3 py-1 text-base shadow-none transition-[color,box-shadow] outline-none selection:bg-primary selection:text-primary-foreground file:inline-flex file:h-7 file:border-0 file:bg-transparent file:text-sm file:font-medium file:text-foreground placeholder:text-muted-foreground disabled:pointer-events-none disabled:cursor-not-allowed disabled:opacity-50 md:text-sm dark:bg-transparent"


{-| Returns focus classes for the rendering context.
-}
focusClasses : Presentation -> String
focusClasses presentation =
    case presentation of
        Standalone ->
            "focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50"

        InputGroupControl ->
            "focus-visible:border-ring focus-visible:ring-0 focus-visible:ring-ring/50"


{-| Returns attributes for an invalid input.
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
placeholderAttributes inputPlaceholder =
    case inputPlaceholder of
        Just placeholderValue ->
            [ placeholder placeholderValue ]

        Nothing ->
            []


{-| Returns attributes for an optional value.
-}
valueAttributes : Maybe String -> List (Attribute msg)
valueAttributes inputValue =
    case inputValue of
        Just currentValue ->
            [ value currentValue ]

        Nothing ->
            []


{-| Returns attributes for an optional input type.
-}
inputTypeAttributes : Maybe InputType -> List (Attribute msg)
inputTypeAttributes inputType =
    case inputType of
        Just configuredType ->
            [ type_ (inputTypeName configuredType) ]

        Nothing ->
            []


{-| Returns the HTML value for an input type.
-}
inputTypeName : InputType -> String
inputTypeName inputType =
    case inputType of
        Email ->
            "email"

        File ->
            "file"

        Number ->
            "number"

        Password ->
            "password"

        Search ->
            "search"

        Text ->
            "text"

        Url ->
            "url"
