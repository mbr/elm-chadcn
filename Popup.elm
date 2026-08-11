module ChadCn.Popup exposing
    ( Align(..)
    , Config
    , Placement
    , Side(..)
    , actualSide
    , alignName
    , placement
    , positionerAttributes
    , sideName
    )

{-| Provides shared anchored-popup positioning.
-}

import Browser.Dom as Dom
import Html exposing (Attribute)
import Html.Attributes exposing (attribute, class, style)


{-| Controls popup alignment along its anchor.
-}
type Align
    = Start
    | Center
    | End


{-| Controls the preferred side of an anchored popup.
-}
type Side
    = Top
    | Bottom
    | Left
    | Right


{-| Describes anchored-popup positioning preferences.
-}
type alias Config =
    { align : Align
    , alignOffset : Float
    , side : Side
    , sideOffset : Float
    }


{-| Describes a collision-adjusted popup placement.
-}
type alias Placement =
    { availableHeight : Float
    , left : Float
    , side : Side
    , top : Float
    , transformOrigin : String
    }


{-| Returns the preferred or measured popup side.
-}
actualSide : Config -> Maybe Placement -> Side
actualSide configuration maybePlacement =
    maybePlacement
        |> Maybe.map .side
        |> Maybe.withDefault configuration.side


{-| Returns attributes for a measured popup positioner.
-}
positionerAttributes : Config -> Maybe Dom.Element -> Maybe Placement -> List (Attribute msg)
positionerAttributes configuration anchor maybePlacement =
    [ class "isolate z-50 outline-none"
    , attribute "data-open" ""
    , attribute "data-align" (alignName configuration.align)
    , attribute "data-side" (sideName (actualSide configuration maybePlacement))
    , style "position" "fixed"
    , style "z-index" "50"
    ]
        ++ (case ( anchor, maybePlacement ) of
                ( Just measuredAnchor, Just popupPlacement ) ->
                    [ style "left" (pixels popupPlacement.left)
                    , style "top" (pixels popupPlacement.top)
                    , style "--anchor-height" (pixels measuredAnchor.element.height)
                    , style "--anchor-width" (pixels measuredAnchor.element.width)
                    , style "--available-height" (pixels popupPlacement.availableHeight)
                    , style "--available-width" (pixels measuredAnchor.viewport.width)
                    , style "--transform-origin" popupPlacement.transformOrigin
                    ]

                _ ->
                    [ style "left" "0"
                    , style "top" "0"
                    , style "visibility" "hidden"
                    ]
           )


{-| Calculates collision-adjusted popup placement.
-}
placement : Config -> Dom.Element -> Dom.Element -> Placement
placement configuration anchor popup =
    let
        anchorBox =
            anchor.element

        anchorLeft =
            anchorBox.x - anchor.viewport.x

        anchorTop =
            anchorBox.y - anchor.viewport.y

        popupHeight =
            popup.element.height

        popupWidth =
            popup.element.width

        placedSide =
            chooseSide configuration.side configuration.sideOffset anchorLeft anchorTop anchor popupWidth popupHeight

        alignedLeft =
            alignedPosition configuration.align configuration.alignOffset anchorLeft anchorBox.width popupWidth

        alignedTop =
            alignedPosition configuration.align configuration.alignOffset anchorTop anchorBox.height popupHeight

        left =
            case placedSide of
                Left ->
                    anchorLeft - popupWidth - configuration.sideOffset

                Right ->
                    anchorLeft + anchorBox.width + configuration.sideOffset

                Top ->
                    clampToViewport popupWidth anchor.viewport.width alignedLeft

                Bottom ->
                    clampToViewport popupWidth anchor.viewport.width alignedLeft

        top =
            case placedSide of
                Top ->
                    anchorTop - popupHeight - configuration.sideOffset

                Bottom ->
                    anchorTop + anchorBox.height + configuration.sideOffset

                Left ->
                    clampToViewport popupHeight anchor.viewport.height alignedTop

                Right ->
                    clampToViewport popupHeight anchor.viewport.height alignedTop
    in
    { availableHeight = max 0 (anchor.viewport.height - top - 5)
    , left = clampToViewport popupWidth anchor.viewport.width left
    , side = placedSide
    , top = clampToViewport popupHeight anchor.viewport.height top
    , transformOrigin = transformOrigin placedSide configuration.align
    }


{-| Chooses the preferred or fallback side according to available space.
-}
chooseSide : Side -> Float -> Float -> Float -> Dom.Element -> Float -> Float -> Side
chooseSide preferred offset anchorLeft anchorTop anchor popupWidth popupHeight =
    let
        leftSpace =
            anchorLeft - offset

        rightSpace =
            anchor.viewport.width - anchorLeft - anchor.element.width - offset

        topSpace =
            anchorTop - offset

        bottomSpace =
            anchor.viewport.height - anchorTop - anchor.element.height - offset
    in
    case preferred of
        Left ->
            if popupWidth <= leftSpace then
                Left

            else if popupWidth <= rightSpace then
                Right

            else if popupHeight <= bottomSpace || bottomSpace >= topSpace then
                Bottom

            else
                Top

        Right ->
            if popupWidth <= rightSpace then
                Right

            else if popupWidth <= leftSpace then
                Left

            else if popupHeight <= bottomSpace || bottomSpace >= topSpace then
                Bottom

            else
                Top

        Top ->
            if popupHeight <= topSpace then
                Top

            else if popupHeight <= bottomSpace then
                Bottom

            else if popupWidth <= rightSpace || rightSpace >= leftSpace then
                Right

            else
                Left

        Bottom ->
            if popupHeight <= bottomSpace then
                Bottom

            else if popupHeight <= topSpace then
                Top

            else if popupWidth <= rightSpace || rightSpace >= leftSpace then
                Right

            else
                Left


{-| Aligns a popup edge with its anchor.
-}
alignedPosition : Align -> Float -> Float -> Float -> Float -> Float
alignedPosition align offset anchorStart anchorSize popupSize =
    case align of
        Start ->
            anchorStart + offset

        Center ->
            anchorStart + (anchorSize - popupSize) / 2 + offset

        End ->
            anchorStart + anchorSize - popupSize + offset


{-| Keeps a popup coordinate inside the viewport.
-}
clampToViewport : Float -> Float -> Float -> Float
clampToViewport popupSize viewportSize coordinate =
    clamp 5 (max 5 (viewportSize - popupSize - 5)) coordinate


{-| Returns the CSS transform origin for a placement.
-}
transformOrigin : Side -> Align -> String
transformOrigin side align =
    case side of
        Top ->
            horizontalOrigin align ++ " bottom"

        Bottom ->
            horizontalOrigin align ++ " top"

        Left ->
            "right " ++ verticalOrigin align

        Right ->
            "left " ++ verticalOrigin align


{-| Returns the horizontal transform origin for an alignment.
-}
horizontalOrigin : Align -> String
horizontalOrigin align =
    case align of
        Start ->
            "left"

        Center ->
            "center"

        End ->
            "right"


{-| Returns the vertical transform origin for an alignment.
-}
verticalOrigin : Align -> String
verticalOrigin align =
    case align of
        Start ->
            "top"

        Center ->
            "center"

        End ->
            "bottom"


{-| Returns an alignment's DOM value.
-}
alignName : Align -> String
alignName align =
    case align of
        Start ->
            "start"

        Center ->
            "center"

        End ->
            "end"


{-| Returns a side's DOM value.
-}
sideName : Side -> String
sideName side =
    case side of
        Top ->
            "top"

        Bottom ->
            "bottom"

        Left ->
            "left"

        Right ->
            "right"


{-| Formats a CSS pixel value.
-}
pixels : Float -> String
pixels value =
    String.fromFloat value ++ "px"
