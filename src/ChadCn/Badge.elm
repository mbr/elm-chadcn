module ChadCn.Badge exposing
    ( Config
    , Variant(..)
    , new
    , view
    , withAttributes
    , withVariant
    )

{-| Provides a reusable badge component intended for extraction into a standalone package.

Ports the shadcn Base UI badge using the Nova style.

-}

import Html exposing (Attribute, Html, span)
import Html.Attributes exposing (attribute, class)


{-| Describes a badge and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , variant : Variant
        }


{-| Describes badge appearance.
-}
type Variant
    = Default
    | Secondary
    | Destructive
    | Outline
    | Ghost
    | Link


{-| Creates a default badge with caller-owned content.
-}
new : List (Html msg) -> Config msg
new content =
    Config
        { attributes = []
        , content = content
        , variant = Default
        }


{-| Adds native attributes to the badge.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the badge appearance.
-}
withVariant : Variant -> Config msg -> Config msg
withVariant variant (Config configuration) =
    Config { configuration | variant = variant }


{-| Renders a configured badge.
-}
view : Config msg -> Html msg
view (Config configuration) =
    span
        ([ attribute "data-slot" "badge"
         , attribute "data-variant" (variantValue configuration.variant)
         , class "group/badge inline-flex h-5 w-fit shrink-0 items-center justify-center gap-1 overflow-hidden rounded-4xl border border-transparent px-2 py-0.5 text-xs font-medium whitespace-nowrap transition-all focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50 has-data-[icon=inline-end]:pr-1.5 has-data-[icon=inline-start]:pl-1.5 aria-invalid:border-destructive aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 [&>svg]:pointer-events-none [&>svg]:size-3!"
         , class (variantClasses configuration.variant)
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Returns the classes for a badge appearance.
-}
variantClasses : Variant -> String
variantClasses variant =
    case variant of
        Default ->
            "bg-primary text-primary-foreground [a]:hover:bg-primary/80"

        Secondary ->
            "bg-secondary text-secondary-foreground [a]:hover:bg-secondary/80"

        Destructive ->
            "bg-destructive/10 text-destructive focus-visible:ring-destructive/20 dark:bg-destructive/20 dark:focus-visible:ring-destructive/40 [a]:hover:bg-destructive/20"

        Outline ->
            "border-border text-foreground [a]:hover:bg-muted [a]:hover:text-muted-foreground"

        Ghost ->
            "hover:bg-muted hover:text-muted-foreground dark:hover:bg-muted/50"

        Link ->
            "text-primary underline-offset-4 hover:underline"


{-| Returns the HTML data value for a badge appearance.
-}
variantValue : Variant -> String
variantValue variant =
    case variant of
        Default ->
            "default"

        Secondary ->
            "secondary"

        Destructive ->
            "destructive"

        Outline ->
            "outline"

        Ghost ->
            "ghost"

        Link ->
            "link"
