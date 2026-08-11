module MenuTests exposing (tests)

import ChadCn.Internal.Menu as Menu
import Expect
import Test exposing (Test, describe, test)


tests : Test
tests =
    describe "shared menu behavior"
        [ test "indexes nested groups and interactive items independently" <|
            \_ ->
                Expect.equal
                    [ GroupSummary 0
                        [ LabelSummary
                        , ItemSummary 0
                        , GroupSummary 1
                            [ LabelSummary
                            , ItemSummary 1
                            ]
                        ]
                    , SeparatorSummary
                    , ItemSummary 2
                    ]
                    (List.map summarize (Menu.index entries))
        , test "collects only interactive items in traversal order" <|
            \_ ->
                Expect.equal
                    [ { index = 0, item = "alpha" }
                    , { index = 1, item = "beta" }
                    , { index = 2, item = "gamma" }
                    ]
                    (Menu.index entries |> Menu.items)
        , test "moves in both directions with wrapping" <|
            \_ ->
                Expect.equal
                    [ Just 2, Just 1, Just 1, Just 3 ]
                    [ Menu.move Menu.Forward (Just 1) [ 1, 2, 3 ]
                    , Menu.move Menu.Backward (Just 2) [ 1, 2, 3 ]
                    , Menu.move Menu.Forward (Just 3) [ 1, 2, 3 ]
                    , Menu.move Menu.Backward (Just 1) [ 1, 2, 3 ]
                    ]
        , test "starts at the traversal boundary when focus is absent or stale" <|
            \_ ->
                Expect.equal
                    [ Just 1, Just 3, Just 1, Just 3 ]
                    [ Menu.move Menu.Forward Nothing [ 1, 2, 3 ]
                    , Menu.move Menu.Backward Nothing [ 1, 2, 3 ]
                    , Menu.move Menu.Forward (Just 99) [ 1, 2, 3 ]
                    , Menu.move Menu.Backward (Just 99) [ 1, 2, 3 ]
                    ]
        , test "has no target when no enabled items remain" <|
            \_ ->
                Expect.equal Nothing (Menu.move Menu.Forward (Just 1) [])
        ]


type Summary
    = GroupSummary Int (List Summary)
    | ItemSummary Int
    | LabelSummary
    | SeparatorSummary


entries : List (Menu.Entry String Never)
entries =
    [ Menu.Group []
        [ Menu.Label [] []
        , Menu.Item "alpha"
        , Menu.Group []
            [ Menu.Label [] []
            , Menu.Item "beta"
            ]
        ]
    , Menu.Separator []
    , Menu.Item "gamma"
    ]


summarize : Menu.IndexedEntry item msg -> Summary
summarize entry =
    case entry of
        Menu.IndexedGroup index _ children ->
            GroupSummary index (List.map summarize children)

        Menu.IndexedItem index _ ->
            ItemSummary index

        Menu.IndexedLabel _ _ ->
            LabelSummary

        Menu.IndexedSeparator _ ->
            SeparatorSummary
