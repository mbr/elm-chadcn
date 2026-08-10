module ChadCn.Button exposing
    ( Config
    , NativeType(..)
    , Size(..)
    , Variant(..)
    , asInputGroupButton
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

import Html exposing (Attribute, Html)
import Html.Attributes exposing (attribute, class, disabled, type_)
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
        , presentation : Presentation
        , size : Size
        , variant : Maybe Variant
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


{-| Describes the context in which a button is rendered.
-}
type Presentation
    = Standalone
    | InputGroupButton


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
        , presentation = Standalone
        , size = Medium
        , variant = Nothing
        }


{-| Applies input-group button defaults.
-}
asInputGroupButton : Config msg -> Config msg
asInputGroupButton (Config configuration) =
    Config { configuration | presentation = InputGroupButton }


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
    Config { configuration | variant = Just variant }


{-| Renders a configured button.
-}
view : Config msg -> Html msg
view (Config configuration) =
    Html.button
        ([ attribute "data-slot" "button"
         , class (baseClasses configuration.presentation)
         , class (variantClasses (configuredVariant configuration.presentation configuration.variant))
         , class (presentationSizeClasses configuration.presentation configuration.size)
         , disabled configuration.disabled
         ]
            ++ dataSizeAttributes configuration.presentation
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
            [ type_ "button" ]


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


{-| Returns base classes for the rendering context.
-}
baseClasses : Presentation -> String
baseClasses presentation =
    case presentation of
        Standalone ->
            "cn-button focus-visible:border-ring focus-visible:ring-ring/50 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive dark:aria-invalid:border-destructive/50 rounded-lg border border-transparent bg-clip-padding text-sm font-medium focus-visible:ring-3 aria-invalid:ring-3 active:not-aria-[haspopup]:translate-y-px [&_svg:not([class*='size-'])]:size-4 group/button inline-flex shrink-0 items-center justify-center whitespace-nowrap transition-all outline-none select-none disabled:pointer-events-none disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0"

        InputGroupButton ->
            "cn-button focus-visible:border-ring focus-visible:ring-ring/50 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive dark:aria-invalid:border-destructive/50 rounded-lg border border-transparent bg-clip-padding text-sm font-medium focus-visible:ring-3 aria-invalid:ring-3 active:not-aria-[haspopup]:translate-y-px [&_svg:not([class*='size-'])]:size-4 group/button shrink-0 justify-center whitespace-nowrap transition-all outline-none select-none disabled:pointer-events-none disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0"


{-| Returns data attributes for the rendering context.
-}
dataSizeAttributes : Presentation -> List (Attribute msg)
dataSizeAttributes presentation =
    case presentation of
        Standalone ->
            []

        InputGroupButton ->
            [ attribute "data-size" "xs" ]


{-| Returns classes for the rendering context.
-}
presentationSizeClasses : Presentation -> Size -> String
presentationSizeClasses presentation size =
    case presentation of
        Standalone ->
            sizeClasses size

        InputGroupButton ->
            "cn-button-size-default h-8 gap-1.5 px-2.5 has-data-[icon=inline-end]:pr-2 has-data-[icon=inline-start]:pl-2 cn-input-group-button gap-2 text-sm flex items-center shadow-none cn-input-group-button-size-xs h-6 gap-1 rounded-[calc(var(--radius)-3px)] px-1.5 [&>svg:not([class*='size-'])]:size-3.5"


{-| Returns classes for a button size.
-}
sizeClasses : Size -> String
sizeClasses size =
    case size of
        ExtraSmall ->
            "cn-button-size-xs h-6 gap-1 rounded-[min(var(--radius-md),10px)] px-2 text-xs in-data-[slot=button-group]:rounded-lg has-data-[icon=inline-end]:pr-1.5 has-data-[icon=inline-start]:pl-1.5 [&_svg:not([class*='size-'])]:size-3"

        Small ->
            "cn-button-size-sm h-7 gap-1 rounded-[min(var(--radius-md),12px)] px-2.5 text-[0.8rem] in-data-[slot=button-group]:rounded-lg has-data-[icon=inline-end]:pr-1.5 has-data-[icon=inline-start]:pl-1.5 [&_svg:not([class*='size-'])]:size-3.5"

        Medium ->
            "cn-button-size-default h-8 gap-1.5 px-2.5 has-data-[icon=inline-end]:pr-2 has-data-[icon=inline-start]:pl-2"

        Large ->
            "cn-button-size-lg h-9 gap-1.5 px-2.5 has-data-[icon=inline-end]:pr-2 has-data-[icon=inline-start]:pl-2"

        Icon ->
            "cn-button-size-icon size-8"

        ExtraSmallIcon ->
            "cn-button-size-icon-xs size-6 rounded-[min(var(--radius-md),10px)] in-data-[slot=button-group]:rounded-lg [&_svg:not([class*='size-'])]:size-3"

        SmallIcon ->
            "cn-button-size-icon-sm size-7 rounded-[min(var(--radius-md),12px)] in-data-[slot=button-group]:rounded-lg"

        LargeIcon ->
            "cn-button-size-icon-lg size-9"


{-| Selects the configured or contextual button appearance.
-}
configuredVariant : Presentation -> Maybe Variant -> Variant
configuredVariant presentation variant =
    case variant of
        Just configured ->
            configured

        Nothing ->
            case presentation of
                Standalone ->
                    Default

                InputGroupButton ->
                    Ghost


{-| Returns classes for a button appearance.
-}
variantClasses : Variant -> String
variantClasses variant =
    case variant of
        Default ->
            "cn-button-variant-default bg-primary text-primary-foreground hover:bg-primary/80"

        Destructive ->
            "cn-button-variant-destructive bg-destructive/10 hover:bg-destructive/20 focus-visible:ring-destructive/20 dark:focus-visible:ring-destructive/40 dark:bg-destructive/20 text-destructive focus-visible:border-destructive/40 dark:hover:bg-destructive/30"

        Outline ->
            "cn-button-variant-outline border-border bg-background hover:bg-muted hover:text-foreground dark:bg-input/30 dark:border-input dark:hover:bg-input/50 aria-expanded:bg-muted aria-expanded:text-foreground"

        Secondary ->
            "cn-button-variant-secondary bg-secondary text-secondary-foreground hover:bg-[color-mix(in_oklch,var(--secondary),var(--foreground)_5%)] aria-expanded:bg-secondary aria-expanded:text-secondary-foreground"

        Ghost ->
            "cn-button-variant-ghost hover:bg-muted hover:text-foreground dark:hover:bg-muted/50 aria-expanded:bg-muted aria-expanded:text-foreground"

        Link ->
            "cn-button-variant-link text-primary underline-offset-4 hover:underline"
