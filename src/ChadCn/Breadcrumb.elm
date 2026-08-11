module ChadCn.Breadcrumb exposing
    ( ellipsis
    , item
    , link
    , list
    , page
    , separator
    , separatorWithContent
    , view
    )

{-| Provides reusable breadcrumb components intended for extraction into a standalone package.

Ports the shadcn Base UI breadcrumb using the Nova style.

-}

import ChadCn.Icon as Icon
import Html exposing (Attribute, Html, a, li, nav, ol, span, text)
import Html.Attributes exposing (attribute, class)
import Svg.Attributes as SvgAttributes


{-| Renders breadcrumb navigation.
-}
view : List (Attribute msg) -> List (Html msg) -> Html msg
view attributes content =
    nav
        ([ attribute "aria-label" "breadcrumb"
         , attribute "data-slot" "breadcrumb"
         , class "cn-breadcrumb"
         ]
            ++ attributes
        )
        content


{-| Renders the ordered breadcrumb path.
-}
list : List (Attribute msg) -> List (Html msg) -> Html msg
list attributes content =
    ol
        ([ attribute "data-slot" "breadcrumb-list"
         , class "cn-breadcrumb-list text-muted-foreground gap-1.5 text-sm flex flex-wrap items-center wrap-break-word"
         ]
            ++ attributes
        )
        content


{-| Renders one breadcrumb entry.
-}
item : List (Attribute msg) -> List (Html msg) -> Html msg
item attributes content =
    li
        ([ attribute "data-slot" "breadcrumb-item"
         , class "cn-breadcrumb-item gap-1 inline-flex items-center"
         ]
            ++ attributes
        )
        content


{-| Renders a breadcrumb link.
-}
link : List (Attribute msg) -> List (Html msg) -> Html msg
link attributes content =
    a
        ([ attribute "data-slot" "breadcrumb-link"
         , class "cn-breadcrumb-link hover:text-foreground transition-colors"
         ]
            ++ attributes
        )
        content


{-| Renders the current breadcrumb page.
-}
page : List (Attribute msg) -> List (Html msg) -> Html msg
page attributes content =
    span
        ([ attribute "data-slot" "breadcrumb-page"
         , attribute "role" "link"
         , attribute "aria-disabled" "true"
         , attribute "aria-current" "page"
         , class "cn-breadcrumb-page text-foreground font-normal"
         ]
            ++ attributes
        )
        content


{-| Renders the default breadcrumb separator.
-}
separator : List (Attribute msg) -> Html msg
separator attributes =
    separatorWithContent attributes
        [ Icon.renderWith [ SvgAttributes.class "cn-rtl-flip" ] Icon.ChevronRight ]


{-| Renders a breadcrumb separator with caller-owned content.
-}
separatorWithContent : List (Attribute msg) -> List (Html msg) -> Html msg
separatorWithContent attributes content =
    li
        ([ attribute "data-slot" "breadcrumb-separator"
         , attribute "role" "presentation"
         , attribute "aria-hidden" "true"
         , class "cn-breadcrumb-separator [&>svg]:size-3.5"
         ]
            ++ attributes
        )
        content


{-| Renders an indicator for omitted breadcrumb entries.
-}
ellipsis : List (Attribute msg) -> Html msg
ellipsis attributes =
    span
        ([ attribute "data-slot" "breadcrumb-ellipsis"
         , attribute "role" "presentation"
         , attribute "aria-hidden" "true"
         , class "cn-breadcrumb-ellipsis size-5 [&>svg]:size-4 flex items-center justify-center"
         ]
            ++ attributes
        )
        [ Icon.render Icon.MoreHorizontal
        , span [ class "sr-only" ] [ text "More" ]
        ]
