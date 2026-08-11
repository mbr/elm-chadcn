module ChadCn.Marker exposing
    ( Config, Variant(..), new, withAttributes, withVariant, view, viewAs
    , icon, content
    )

{-| Provides reusable conversation marker components.

Ports the shadcn Base UI marker at commit `4baadbc6517070ae8f8feb2c97037adc2b305544`
using the Nova style.

This presentation set primarily targets human conversation. AI response, reasoning,
source, and tool presentation belongs in dedicated AI components.

@docs Config, Variant, new, withAttributes, withVariant, view, viewAs
@docs icon, content

-}

import Html exposing (Attribute, Html, div, span)
import Html.Attributes exposing (attribute, class)


{-| Describes a marker and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , variant : Variant
        }


{-| Describes a marker's visual structure.
-}
type Variant
    = Default
    | Separator
    | Border


{-| Creates a default marker with caller-owned content.
-}
new : List (Html msg) -> Config msg
new markerContent =
    Config
        { attributes = []
        , content = markerContent
        , variant = Default
        }


{-| Adds native attributes to the marker root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the marker's visual structure.
-}
withVariant : Variant -> Config msg -> Config msg
withVariant variant (Config configuration) =
    Config { configuration | variant = variant }


{-| Renders a configured marker.
-}
view : Config msg -> Html msg
view =
    viewAs div


{-| Renders a configured marker with a caller-selected element.
-}
viewAs :
    (List (Attribute msg) -> List (Html msg) -> Html msg)
    -> Config msg
    -> Html msg
viewAs render (Config configuration) =
    render
        ([ attribute "data-slot" "marker"
         , attribute "data-variant" (variantValue configuration.variant)
         , class "cn-marker min-h-4 gap-2 text-left text-sm text-muted-foreground [a]:underline [a]:underline-offset-3 [a]:hover:text-foreground [&_svg:not([class*='size-'])]:size-4 group/marker relative flex w-full items-center"
         , class (variantClass configuration.variant)
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Renders a decorative marker icon.
-}
icon : List (Attribute msg) -> List (Html msg) -> Html msg
icon attributes iconContent =
    span
        ([ attribute "data-slot" "marker-icon"
         , attribute "aria-hidden" "true"
         , class "cn-marker-icon size-4 [&_svg:not([class*='size-'])]:size-4 shrink-0"
         ]
            ++ attributes
        )
        iconContent


{-| Renders a marker's text or interactive content.
-}
content : List (Attribute msg) -> List (Html msg) -> Html msg
content attributes markerContent =
    span
        ([ attribute "data-slot" "marker-content"
         , class "cn-marker-content group-data-[variant=separator]/marker:flex-none group-data-[variant=separator]/marker:text-center *:[a]:underline *:[a]:underline-offset-3 *:[a]:hover:text-foreground min-w-0 wrap-break-word"
         ]
            ++ attributes
        )
        markerContent


{-| Returns the HTML data value for a marker variant.
-}
variantValue : Variant -> String
variantValue variant =
    case variant of
        Default ->
            "default"

        Separator ->
            "separator"

        Border ->
            "border"


{-| Returns the class for a marker variant.
-}
variantClass : Variant -> String
variantClass variant =
    case variant of
        Default ->
            "cn-marker-variant-default"

        Separator ->
            "cn-marker-variant-separator before:mr-1 before:h-px before:min-w-0 before:flex-1 before:bg-border after:ml-1 after:h-px after:min-w-0 after:flex-1 after:bg-border"

        Border ->
            "cn-marker-variant-border border-b border-border pb-2"
