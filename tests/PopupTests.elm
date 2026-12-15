module PopupTests exposing (tests)

import Browser.Dom as Dom
import ChadCn.Internal.Popup as Popup
import ChadCn.Popup.Types exposing (Align(..), Side(..))
import Expect
import Test exposing (Test, describe, test)


tests : Test
tests =
    describe "anchored popup placement"
        [ test "retains every preferred side when space is available" <|
            \_ ->
                [ Left, Right, Top, Bottom ]
                    |> List.map
                        (\preferred ->
                            Popup.placement
                                (config preferred Center)
                                centeredAnchor
                                smallPopup
                                |> .side
                        )
                    |> Expect.equal [ Left, Right, Top, Bottom ]
        , test "uses opposite and cross-axis fallbacks" <|
            \_ ->
                [ ( config Bottom Start
                  , element 100 560 80 30
                  , smallPopup
                  )
                , ( config Right Start
                  , element 850 100 100 30
                  , smallPopup
                  )
                , ( config Top Start
                  , element 5 5 20 20
                  , element 0 0 900 700
                  )
                ]
                    |> List.map
                        (\( configuration, anchor, popup ) ->
                            Popup.placement configuration anchor popup |> .side
                        )
                    |> Expect.equal [ Top, Left, Right ]
        , test "applies viewport scrolling, alignment, offsets, and clamping" <|
            \_ ->
                let
                    anchor =
                        { centeredAnchor
                            | viewport =
                                { x = 50
                                , y = 25
                                , width = 1000
                                , height = 600
                                }
                            , element =
                                { x = 450
                                , y = 225
                                , width = 100
                                , height = 30
                                }
                        }

                    placed =
                        Popup.placement
                            { align = End
                            , alignOffset = 6
                            , side = Right
                            , sideOffset = 4
                            }
                            anchor
                            smallPopup
                in
                Expect.equal
                    { availableHeight = 499
                    , left = 504
                    , side = Right
                    , top = 96
                    , transformOrigin = "left bottom"
                    }
                    placed
        , test "advances through anchor and popup measurement" <|
            \_ ->
                let
                    opened =
                        Popup.open Popup.init

                    ( withAnchor, anchorEffect ) =
                        Popup.update (Popup.MeasuredAnchor (Ok centeredAnchor)) opened

                    ( ready, popupEffect ) =
                        Popup.update (Popup.MeasuredPopup (Ok smallPopup)) withAnchor
                in
                Expect.equal
                    { anchorEffect = Popup.MeasurePopup
                    , open = True
                    , popupEffect = Popup.PlacementReady
                    , side = Just Bottom
                    }
                    { anchorEffect = anchorEffect
                    , open = Popup.isOpen ready
                    , popupEffect = popupEffect
                    , side =
                        Popup.placementFor (config Bottom Start) ready
                            |> Maybe.map .side
                    }
        , test "follows movement, remeasures on resize without hiding and closes on failure" <|
            \_ ->
                let
                    opened =
                        Popup.open Popup.init

                    ( withAnchor, _ ) =
                        Popup.update (Popup.MeasuredAnchor (Ok centeredAnchor)) opened

                    ( ready, _ ) =
                        Popup.update (Popup.MeasuredPopup (Ok smallPopup)) withAnchor

                    movedAnchor =
                        element 400 180 100 30

                    ( moved, moveEffect ) =
                        Popup.update (Popup.AnchorChanged centeredAnchor (Ok movedAnchor)) ready

                    ( resized, resizeEffect ) =
                        Popup.update (Popup.AnchorChanged movedAnchor (Ok (element 400 180 150 30))) moved

                    ( failed, failureEffect ) =
                        Popup.update
                            (Popup.MeasuredPopup (Err (Dom.NotFound "popup")))
                            resized
                in
                Expect.equal
                    { failedOpen = False
                    , failureEffect = Popup.Closed
                    , moveEffect = Popup.Repositioned
                    , top = Just 210
                    , resizeEffect = Popup.MeasurePopup
                    }
                    { failedOpen = Popup.isOpen failed
                    , failureEffect = failureEffect
                    , moveEffect = moveEffect
                    , top = Popup.placementFor (config Bottom Start) resized |> Maybe.map .top
                    , resizeEffect = resizeEffect
                    }
        ]


config : Side -> Align -> Popup.Config
config side align =
    { align = align
    , alignOffset = 0
    , side = side
    , sideOffset = 0
    }


centeredAnchor : Dom.Element
centeredAnchor =
    element 400 250 100 30


smallPopup : Dom.Element
smallPopup =
    element 0 0 160 140


element : Float -> Float -> Float -> Float -> Dom.Element
element x y width height =
    { scene =
        { width = 1000
        , height = 600
        }
    , viewport =
        { x = 0
        , y = 0
        , width = 1000
        , height = 600
        }
    , element =
        { x = x
        , y = y
        , width = width
        , height = height
        }
    }
