module ChadCn.Button exposing
    ( Config
    , NativeType(..)
    , Size(..)
    , Variant(..)
    , new
    , view
    , withAttributes
    , withDisabled
    , withOnClick
    , withSize
    , withType
    , withVariant
    )

{-| Provides a reusable button component intended for extraction into a standalone package.
-}

import Html exposing (Html)
import Html.Attributes exposing (Attribute, attribute, class, disabled, type_)
import Html.Events exposing (onClick)


{-| Describes a button and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , disabled : Bool
        , nativeType : Maybe NativeType
        , onClick : Maybe msg
        , size : Size
        , variant : Variant
        }


{-| Describes native button behavior.
-}
type NativeType
    = Button
    | Reset
    | Submit


{-| Describes button size.
-}
type Size
    = ExtraSmall
    | Small
    | Medium
    | Large
    | Icon
    | ExtraSmallIcon
    | SmallIcon
    | LargeIcon


{-| Describes button appearance.
-}
type Variant
    = Default
    | Destructive
    | Outline
    | Secondary
    | Ghost
    | Link


{-| Creates a default button with caller-owned content.
-}
new : List (Html msg) -> Config msg
new content =
    Config
        { attributes = []
        , content = content
        , disabled = False
        , nativeType = Nothing
        , onClick = Nothing
        , size = Medium
        , variant = Default
        }


{-| Adds native attributes to the button.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets whether the button is disabled.
-}
withDisabled : Bool -> Config msg -> Config msg
withDisabled isDisabled (Config configuration) =
    Config { configuration | disabled = isDisabled }


{-| Sets the message emitted when the button is clicked.
-}
withOnClick : msg -> Config msg -> Config msg
withOnClick message (Config configuration) =
    Config { configuration | onClick = Just message }


{-| Sets the button size.
-}
withSize : Size -> Config msg -> Config msg
withSize size (Config configuration) =
    Config { configuration | size = size }


{-| Sets the native button behavior.
-}
withType : NativeType -> Config msg -> Config msg
withType nativeType (Config configuration) =
    Config { configuration | nativeType = Just nativeType }


{-| Sets the button appearance.
-}
withVariant : Variant -> Config msg -> Config msg
withVariant variant (Config configuration) =
    Config { configuration | variant = variant }


{-| Renders a configured button.
-}
view : Config msg -> Html msg
view (Config configuration) =
    Html.button
        ([ attribute "data-size" (sizeName configuration.size)
         , attribute "data-slot" "button"
         , attribute "data-variant" (variantName configuration.variant)
         , class "inline-flex shrink-0 items-center justify-center gap-2 rounded-md text-sm font-medium whitespace-nowrap transition-all outline-none focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50 disabled:pointer-events-none disabled:opacity-50 aria-invalid:border-destructive aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"
         , class (variantClasses configuration.variant)
         , class (sizeClasses configuration.size)
         , disabled configuration.disabled
         ]
            ++ nativeTypeAttributes configuration.nativeType
            ++ onClickAttributes configuration.onClick
            ++ configuration.attributes
        )
        configuration.content


{-| Returns attributes for an optional click message.
-}
onClickAttributes : Maybe msg -> List (Attribute msg)
onClickAttributes message =
    case message of
        Just clickMessage ->
            [ onClick clickMessage ]

        Nothing ->
            []


{-| Returns attributes for an optional native button type.
-}
nativeTypeAttributes : Maybe NativeType -> List (Attribute msg)
nativeTypeAttributes nativeType =
    case nativeType of
        Just configuredType ->
            [ type_ (nativeTypeName configuredType) ]

        Nothing ->
            []


{-| Returns the HTML value for a native button type.
-}
nativeTypeName : NativeType -> String
nativeTypeName nativeType =
    case nativeType of
        Button ->
            "button"

        Reset ->
            "reset"

        Submit ->
            "submit"


{-| Returns the data attribute value for a button size.
-}
sizeName : Size -> String
sizeName size =
    case size of
        ExtraSmall ->
            "xs"

        Small ->
            "sm"

        Medium ->
            "default"

        Large ->
            "lg"

        Icon ->
            "icon"

        ExtraSmallIcon ->
            "icon-xs"

        SmallIcon ->
            "icon-sm"

        LargeIcon ->
            "icon-lg"


{-| Returns classes for a button size.
-}
sizeClasses : Size -> String
sizeClasses size =
    case size of
        ExtraSmall ->
            "h-6 gap-1 rounded-md px-2 text-xs has-[>svg]:px-1.5 [&_svg:not([class*='size-'])]:size-3"

        Small ->
            "h-8 gap-1.5 rounded-md px-3 has-[>svg]:px-2.5"

        Medium ->
            "h-9 px-4 py-2 has-[>svg]:px-3"

        Large ->
            "h-10 rounded-md px-6 has-[>svg]:px-4"

        Icon ->
            "size-9"

        ExtraSmallIcon ->
            "size-6 rounded-md [&_svg:not([class*='size-'])]:size-3"

        SmallIcon ->
            "size-8"

        LargeIcon ->
            "size-10"


{-| Returns the data attribute value for a button appearance.
-}
variantName : Variant -> String
variantName variant =
    case variant of
        Default ->
            "default"

        Destructive ->
            "destructive"

        Outline ->
            "outline"

        Secondary ->
            "secondary"

        Ghost ->
            "ghost"

        Link ->
            "link"


{-| Returns classes for a button appearance.
-}
variantClasses : Variant -> String
variantClasses variant =
    case variant of
        Default ->
            "bg-primary text-primary-foreground hover:bg-primary/90"

        Destructive ->
            "bg-destructive text-white hover:bg-destructive/90 focus-visible:ring-destructive/20 dark:bg-destructive/60 dark:focus-visible:ring-destructive/40"

        Outline ->
            "border bg-background shadow-xs hover:bg-accent hover:text-accent-foreground dark:border-input dark:bg-input/30 dark:hover:bg-input/50"

        Secondary ->
            "bg-secondary text-secondary-foreground hover:bg-secondary/80"

        Ghost ->
            "hover:bg-accent hover:text-accent-foreground dark:hover:bg-accent/50"

        Link ->
            "text-primary underline-offset-4 hover:underline"
