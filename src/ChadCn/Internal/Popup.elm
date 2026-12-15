module ChadCn.Internal.Popup exposing
    ( Config
    , Effect(..)
    , Event(..)
    , Placement
    , State
    , actualSide
    , alignName
    , close
    , init
    , isOpen
    , measure
    , open
    , perform
    , placement
    , placementFor
    , positionerAttributes
    , sideName
    , subscriptions
    , update
    )

{-| Provides shared anchored-popup behavior.
-}

import Browser.Dom as Dom
import Browser.Events
import ChadCn.Popup.Types exposing (Align(..), Side(..))
import Html exposing (Attribute)
import Html.Attributes exposing (attribute, class)
import Json.Decode as Decode
import Task


{-| Describes anchored-popup positioning preferences.
-}
type alias Config =
    { align : Align
    , alignOffset : Float
    , side : Side
    , sideOffset : Float
    }


{-| Holds anchored-popup visibility and measurements.
-}
type State
    = State
        { anchor : Maybe Dom.Element
        , open : Bool
        , popup : Maybe Dom.Element
        }


{-| Describes measurement events handled by an anchored popup.
-}
type Event
    = MeasuredAnchor (Result Dom.Error Dom.Element)
    | MeasuredPopup (Result Dom.Error Dom.Element)
    | AnchorChanged Dom.Element (Result Dom.Error Dom.Element)


{-| Describes effects requested by an anchored popup transition.
-}
type Effect
    = NoEffect
    | MeasurePopup
    | PlacementReady
    | Repositioned
    | Closed


{-| Describes a collision-adjusted popup placement.
-}
type alias Placement =
    { availableHeight : Float
    , left : Float
    , side : Side
    , top : Float
    , transformOrigin : String
    }


{-| Creates closed popup state without measurements.
-}
init : State
init =
    State
        { anchor = Nothing
        , open = False
        , popup = Nothing
        }


{-| Returns whether a popup is open.
-}
isOpen : State -> Bool
isOpen (State state) =
    state.open


{-| Opens a popup and clears stale measurements.
-}
open : State -> State
open (State state) =
    State
        { state
            | anchor = Nothing
            , open = True
            , popup = Nothing
        }


{-| Closes a popup and clears transient measurements.
-}
close : State -> State
close (State state) =
    State
        { state
            | anchor = Nothing
            , open = False
            , popup = Nothing
        }


{-| Applies a popup measurement event and requests its next effect.
-}
update : Event -> State -> ( State, Effect )
update event ((State state) as current) =
    if not state.open then
        ( current, NoEffect )

    else
        case event of
            MeasuredAnchor (Ok anchor) ->
                ( State { state | anchor = Just anchor }, MeasurePopup )

            MeasuredPopup (Ok popup) ->
                ( State { state | popup = Just popup }
                , if state.popup == Nothing then
                    PlacementReady

                  else
                    Repositioned
                )

            AnchorChanged previous (Ok anchor) ->
                if state.anchor /= Just previous then
                    ( current, NoEffect )

                else
                    ( State { state | anchor = Just anchor }
                    , if needsMeasurement previous anchor then
                        MeasurePopup

                      else
                        Repositioned
                    )

            AnchorChanged previous (Err _) ->
                if state.anchor == Just previous then
                    ( close current, Closed )

                else
                    ( current, NoEffect )

            MeasuredAnchor (Err _) ->
                ( close current, Closed )

            MeasuredPopup (Err _) ->
                ( close current, Closed )


{-| Position changes alone do not invalidate the measured content size.
-}
needsMeasurement : Dom.Element -> Dom.Element -> Bool
needsMeasurement previous anchor =
    let
        dimensions node =
            ( node.element.width, node.viewport.width, node.viewport.height )
    in
    dimensions previous /= dimensions anchor


{-| Starts tracking after placement. Only the initial visible placement takes focus.
-}
perform :
    { triggerId : String
    , contentId : String
    , translate : Event -> msg
    , onOpen : Cmd msg
    , onPlacement : Cmd msg
    }
    -> State
    -> Effect
    -> Cmd msg
perform config state effect =
    let
        track =
            Cmd.batch
                [ watch config.translate config.triggerId config.contentId state
                , config.onPlacement
                ]
    in
    case effect of
        MeasurePopup ->
            measure (config.translate << MeasuredPopup) config.contentId

        PlacementReady ->
            Cmd.batch [ track, config.onOpen ]

        Repositioned ->
            track

        Closed ->
            Cmd.none

        NoEffect ->
            Cmd.none


{-| Measures an element for a popup transition.
-}
measure : (Result Dom.Error Dom.Element -> msg) -> String -> Cmd msg
measure toMessage elementId =
    Dom.getElement elementId
        |> Task.attempt toMessage


{-| Tracks document and nested scrolling without sending idle frames through the app.
-}
watch : (Event -> msg) -> String -> String -> State -> Cmd msg
watch translate triggerId contentId (State state) =
    case state.anchor of
        Just anchor ->
            waitForMovement triggerId contentId anchor
                |> Task.attempt (translate << AnchorChanged anchor)

        Nothing ->
            Cmd.none


{-| Elm has no global scroll subscription. DOM reads run on animation frames;
checking the content between reads stops the task when the popup unmounts.
-}
waitForMovement : String -> String -> Dom.Element -> Task.Task Dom.Error Dom.Element
waitForMovement triggerId contentId previous =
    Dom.getElement triggerId
        |> Task.andThen
            (\anchor ->
                if anchor.element == previous.element && anchor.viewport == previous.viewport then
                    Dom.getElement contentId
                        |> Task.andThen (\_ -> waitForMovement triggerId contentId previous)

                else
                    Task.succeed anchor
            )


{-| Dismisses on presses outside this popup without hiding them from its siblings.
-}
subscriptions : String -> msg -> State -> Sub msg
subscriptions rootId dismissed state =
    if isOpen state then
        Browser.Events.onMouseDown
            (Decode.field "target" (isInside rootId)
                |> Decode.andThen
                    (\inside ->
                        if inside then
                            Decode.fail "Inside the popup"

                        else
                            Decode.succeed dismissed
                    )
            )

    else
        Sub.none


{-| Checks the event target and its ancestors, including nested trigger markup.
-}
isInside : String -> Decode.Decoder Bool
isInside rootId =
    Decode.field "id" Decode.string
        |> Decode.andThen
            (\elementId ->
                if elementId == rootId then
                    Decode.succeed True

                else
                    Decode.field "parentElement"
                        (Decode.oneOf [ Decode.null False, Decode.lazy (\_ -> isInside rootId) ])
            )


{-| Returns the preferred or measured popup side.
-}
actualSide : Config -> Maybe Placement -> Side
actualSide configuration maybePlacement =
    maybePlacement
        |> Maybe.map .side
        |> Maybe.withDefault configuration.side


{-| Returns placement when both popup elements are measured.
-}
placementFor : Config -> State -> Maybe Placement
placementFor configuration (State state) =
    Maybe.map2 (placement configuration) state.anchor state.popup


{-| Returns attributes for a measured popup positioner.
-}
positionerAttributes : Config -> State -> Maybe Placement -> List (Attribute msg)
positionerAttributes configuration (State state) maybePlacement =
    [ class "isolate z-50 outline-none"
    , attribute "data-open" ""
    , attribute "data-align" (alignName configuration.align)
    , attribute "data-side" (sideName (actualSide configuration maybePlacement))
    , attribute "style" (positionerStyle state.anchor maybePlacement)
    ]


{-| Elm's style properties use JS assignment, which cannot set CSS variables.
Write one style attribute, including the anchor width before measuring content.
-}
positionerStyle : Maybe Dom.Element -> Maybe Placement -> String
positionerStyle maybeAnchor maybePlacement =
    let
        dimensions =
            case maybeAnchor of
                Just anchor ->
                    [ "--anchor-height: " ++ pixels anchor.element.height
                    , "--anchor-width: " ++ pixels anchor.element.width
                    , "--available-width: " ++ pixels anchor.viewport.width
                    ]

                Nothing ->
                    []

        position =
            case maybePlacement of
                Just placed ->
                    [ "left: " ++ pixels placed.left
                    , "top: " ++ pixels placed.top
                    , "--available-height: " ++ pixels placed.availableHeight
                    , "--transform-origin: " ++ placed.transformOrigin
                    ]

                Nothing ->
                    [ "left: 0", "top: 0", "visibility: hidden" ]
    in
    String.join "; " ([ "position: fixed", "z-index: 50" ] ++ dimensions ++ position)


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
