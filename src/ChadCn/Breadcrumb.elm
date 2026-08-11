module ChadCn.Breadcrumb exposing (view, list, item, link, page, separator, separatorWithContent, ellipsis)

{-| Provides breadcrumb components.

The implementation follows the shadcn Base UI structure and Nova defaults.

@docs view, list, item, link, page, separator, separatorWithContent, ellipsis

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
         , class "text-muted-foreground gap-1.5 text-sm flex flex-wrap items-center wrap-break-word"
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
         , class "gap-1 inline-flex items-center"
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
         , class "hover:text-foreground transition-colors"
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
         , class "text-foreground font-normal"
         ]
            ++ attributes
        )
        content


{-| Renders the default breadcrumb separator.
-}
separator : List (Attribute msg) -> Html msg
separator attributes =
    separatorWithContent attributes
        [ Icon.renderWith [ SvgAttributes.class "rtl:rotate-180" ] Icon.ChevronRight ]


{-| Renders a breadcrumb separator with caller-owned content.
-}
separatorWithContent : List (Attribute msg) -> List (Html msg) -> Html msg
separatorWithContent attributes content =
    li
        ([ attribute "data-slot" "breadcrumb-separator"
         , attribute "role" "presentation"
         , attribute "aria-hidden" "true"
         , class "[&>svg]:size-3.5"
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
         , class "size-5 [&>svg]:size-4 flex items-center justify-center"
         ]
            ++ attributes
        )
        [ Icon.render Icon.MoreHorizontal
        , span [ class "sr-only" ] [ text "More" ]
        ]
