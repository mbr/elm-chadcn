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

import Html exposing (Attribute, Html, a, li, nav, ol, span, text)
import Html.Attributes exposing (attribute, class)
import Svg exposing (circle, path, svg)
import Svg.Attributes as SvgAttributes exposing (cx, cy, d, fill, r, stroke, strokeLinecap, strokeLinejoin, strokeWidth, viewBox)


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
         , class "cn-breadcrumb-list flex flex-wrap items-center wrap-break-word"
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
         , class "cn-breadcrumb-item inline-flex items-center"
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
         , class "cn-breadcrumb-link"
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
         , class "cn-breadcrumb-page"
         ]
            ++ attributes
        )
        content


{-| Renders the default breadcrumb separator.
-}
separator : List (Attribute msg) -> Html msg
separator attributes =
    separatorWithContent attributes [ chevronRightIcon ]


{-| Renders a breadcrumb separator with caller-owned content.
-}
separatorWithContent : List (Attribute msg) -> List (Html msg) -> Html msg
separatorWithContent attributes content =
    li
        ([ attribute "data-slot" "breadcrumb-separator"
         , attribute "role" "presentation"
         , attribute "aria-hidden" "true"
         , class "cn-breadcrumb-separator"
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
         , class "cn-breadcrumb-ellipsis flex items-center justify-center"
         ]
            ++ attributes
        )
        [ moreHorizontalIcon
        , span [ class "sr-only" ] [ text "More" ]
        ]


{-| Renders the default separator icon.
-}
chevronRightIcon : Html msg
chevronRightIcon =
    svg
        [ attribute "aria-hidden" "true"
        , SvgAttributes.class "cn-rtl-flip"
        , fill "none"
        , stroke "currentColor"
        , strokeLinecap "round"
        , strokeLinejoin "round"
        , strokeWidth "2"
        , viewBox "0 0 24 24"
        ]
        [ path [ d "m9 18 6-6-6-6" ] [] ]


{-| Renders the collapsed-path icon.
-}
moreHorizontalIcon : Html msg
moreHorizontalIcon =
    svg
        [ attribute "aria-hidden" "true"
        , fill "none"
        , stroke "currentColor"
        , strokeLinecap "round"
        , strokeLinejoin "round"
        , strokeWidth "2"
        , viewBox "0 0 24 24"
        ]
        [ circle [ cx "12", cy "12", r "1" ] []
        , circle [ cx "19", cy "12", r "1" ] []
        , circle [ cx "5", cy "12", r "1" ] []
        ]
