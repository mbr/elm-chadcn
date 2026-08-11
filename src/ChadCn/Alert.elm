module ChadCn.Alert exposing
    ( Config, Variant(..), new, withAttributes, withVariant, view
    , title, description, action
    )

{-| Provides a reusable alert component.

Ports the shadcn Base UI alert using the Nova style.

@docs Config, Variant, new, withAttributes, withVariant, view
@docs title, description, action

-}

import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class)


{-| Describes an alert and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , variant : Variant
        }


{-| Describes alert appearance.
-}
type Variant
    = Default
    | Destructive


{-| Creates a default alert with caller-owned content.
-}
new : List (Html msg) -> Config msg
new content =
    Config
        { attributes = []
        , content = content
        , variant = Default
        }


{-| Adds native attributes to the alert.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the alert appearance.
-}
withVariant : Variant -> Config msg -> Config msg
withVariant variant (Config configuration) =
    Config { configuration | variant = variant }


{-| Renders alert title content.
-}
title : List (Html msg) -> Html msg
title content =
    div
        [ attribute "data-slot" "alert-title"
        , class "cn-alert-title font-medium group-has-[>svg]/alert:col-start-2 [&_a]:underline [&_a]:underline-offset-3 [&_a]:hover:text-foreground"
        ]
        content


{-| Renders alert description content.
-}
description : List (Html msg) -> Html msg
description content =
    div
        [ attribute "data-slot" "alert-description"
        , class "cn-alert-description text-muted-foreground text-sm text-balance md:text-pretty [&_p:not(:last-child)]:mb-4 [&_a]:underline [&_a]:underline-offset-3 [&_a]:hover:text-foreground"
        ]
        content


{-| Renders alert action content.
-}
action : List (Html msg) -> Html msg
action content =
    div
        [ attribute "data-slot" "alert-action"
        , class "cn-alert-action absolute top-2 right-2"
        ]
        content


{-| Renders a configured alert.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-slot" "alert"
         , attribute "role" "alert"
         , class "cn-alert grid gap-0.5 rounded-lg border px-2.5 py-2 text-left text-sm has-data-[slot=alert-action]:relative has-data-[slot=alert-action]:pr-18 has-[>svg]:grid-cols-[auto_1fr] has-[>svg]:gap-x-2 *:[svg]:row-span-2 *:[svg]:translate-y-0.5 *:[svg]:text-current *:[svg:not([class*='size-'])]:size-4 group/alert relative w-full"
         , class (variantClass configuration.variant)
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Returns the class for an alert appearance.
-}
variantClass : Variant -> String
variantClass variant =
    case variant of
        Default ->
            "cn-alert-variant-default bg-card text-card-foreground"

        Destructive ->
            "cn-alert-variant-destructive text-destructive bg-card *:data-[slot=alert-description]:text-destructive/90 *:[svg]:text-current"
