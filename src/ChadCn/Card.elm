module ChadCn.Card exposing
    ( Config, Size(..), new, withAttributes, withSize, view
    , header, title, description, action, content, footer
    )

{-| Provides reusable card components.

Ports the shadcn Base UI card using the Nova style.

@docs Config, Size, new, withAttributes, withSize, view
@docs header, title, description, action, content, footer

-}

import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class)


{-| Describes a card and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , size : Size
        }


{-| Controls the spacing and typography of a card.
-}
type Size
    = Default
    | Small


{-| Creates a default-sized card with caller-owned content.
-}
new : List (Html msg) -> Config msg
new cardContent =
    Config
        { attributes = []
        , content = cardContent
        , size = Default
        }


{-| Adds native attributes to the card root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the card's spacing and typography size.
-}
withSize : Size -> Config msg -> Config msg
withSize size (Config configuration) =
    Config { configuration | size = size }


{-| Renders a configured card.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-slot" "card"
         , attribute "data-size" (sizeValue configuration.size)
         , class "group/card flex flex-col gap-(--card-spacing) overflow-hidden rounded-xl bg-card py-(--card-spacing) text-sm text-card-foreground ring-1 ring-foreground/10 [--card-spacing:--spacing(4)] has-data-[slot=card-footer]:pb-0 has-[>img:first-child]:pt-0 data-[size=sm]:[--card-spacing:--spacing(3)] data-[size=sm]:has-data-[slot=card-footer]:pb-0 *:[img:first-child]:rounded-t-xl *:[img:last-child]:rounded-b-xl"
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Renders a card header.
-}
header : List (Attribute msg) -> List (Html msg) -> Html msg
header attributes headerContent =
    div
        ([ attribute "data-slot" "card-header"
         , class "group/card-header @container/card-header grid auto-rows-min items-start gap-1 rounded-t-xl px-(--card-spacing) has-data-[slot=card-action]:grid-cols-[1fr_auto] has-data-[slot=card-description]:grid-rows-[auto_auto] [.border-b]:pb-(--card-spacing)"
         ]
            ++ attributes
        )
        headerContent


{-| Renders a card title.
-}
title : List (Attribute msg) -> List (Html msg) -> Html msg
title attributes titleContent =
    div
        ([ attribute "data-slot" "card-title"
         , class "cn-font-heading font-heading text-base leading-snug font-medium group-data-[size=sm]/card:text-sm"
         ]
            ++ attributes
        )
        titleContent


{-| Renders supporting card-header text.
-}
description : List (Attribute msg) -> List (Html msg) -> Html msg
description attributes descriptionContent =
    div
        ([ attribute "data-slot" "card-description"
         , class "text-sm text-muted-foreground"
         ]
            ++ attributes
        )
        descriptionContent


{-| Renders content aligned to the top-right of a card header.
-}
action : List (Attribute msg) -> List (Html msg) -> Html msg
action attributes actionContent =
    div
        ([ attribute "data-slot" "card-action"
         , class "col-start-2 row-span-2 row-start-1 self-start justify-self-end"
         ]
            ++ attributes
        )
        actionContent


{-| Renders the main body of a card.
-}
content : List (Attribute msg) -> List (Html msg) -> Html msg
content attributes body =
    div
        ([ attribute "data-slot" "card-content"
         , class "px-(--card-spacing)"
         ]
            ++ attributes
        )
        body


{-| Renders a card footer.
-}
footer : List (Attribute msg) -> List (Html msg) -> Html msg
footer attributes footerContent =
    div
        ([ attribute "data-slot" "card-footer"
         , class "flex items-center rounded-b-xl border-t bg-muted/50 p-(--card-spacing)"
         ]
            ++ attributes
        )
        footerContent


{-| Returns the HTML data value for a card size.
-}
sizeValue : Size -> String
sizeValue size =
    case size of
        Default ->
            "default"

        Small ->
            "sm"
