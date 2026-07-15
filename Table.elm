module ChadCn.Table exposing
    ( Column
    , Config
    , Row
    , addCell
    , addColumn
    , addRow
    , new
    , newColumn
    , newRow
    , view
    , withCaption
    , withFooter
    )

{-| Provides a reusable table component intended for extraction into a standalone package.
-}

import Html exposing (Html, caption, div, table, tbody, td, tfoot, th, thead, tr)
import Html.Attributes exposing (attribute, class)


{-| Describes a table and its contents.
-}
type Config msg
    = Config
        { caption : Maybe (Html msg)
        , columns : List (Column msg)
        , footer : Maybe (Row msg)
        , rows : List (Row msg)
        }


{-| Describes a table column heading.
-}
type Column msg
    = Column (Html msg)


{-| Describes a row of table cells.
-}
type Row msg
    = Row (List (Html msg))


{-| Creates an empty table configuration.
-}
new : Config msg
new =
    Config
        { caption = Nothing
        , columns = []
        , footer = Nothing
        , rows = []
        }


{-| Creates a column heading.
-}
newColumn : Html msg -> Column msg
newColumn content =
    Column content


{-| Adds a column heading to a table.
-}
addColumn : Column msg -> Config msg -> Config msg
addColumn column (Config configuration) =
    Config { configuration | columns = column :: configuration.columns }


{-| Creates an empty table row.
-}
newRow : Row msg
newRow =
    Row []


{-| Adds a cell to a table row.
-}
addCell : Html msg -> Row msg -> Row msg
addCell cell (Row cells) =
    Row (cell :: cells)


{-| Adds a row to a table.
-}
addRow : Row msg -> Config msg -> Config msg
addRow row (Config configuration) =
    Config { configuration | rows = row :: configuration.rows }


{-| Adds a caption to a table.
-}
withCaption : Html msg -> Config msg -> Config msg
withCaption tableCaption (Config configuration) =
    Config { configuration | caption = Just tableCaption }


{-| Adds a footer row to a table.
-}
withFooter : Row msg -> Config msg -> Config msg
withFooter footer (Config configuration) =
    Config { configuration | footer = Just footer }


{-| Renders a configured table.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        [ attribute "data-slot" "table-container"
        , class "relative w-full overflow-x-auto"
        ]
        [ table
            [ attribute "data-slot" "table"
            , class "w-full caption-bottom text-sm"
            ]
            (viewCaption configuration.caption
                ++ viewHeader configuration.columns
                ++ [ viewBody configuration.rows ]
                ++ viewFooter configuration.footer
            )
        ]


{-| Renders an optional table caption.
-}
viewCaption : Maybe (Html msg) -> List (Html msg)
viewCaption maybeCaption =
    case maybeCaption of
        Just content ->
            [ caption
                [ attribute "data-slot" "table-caption"
                , class "mt-4 text-sm text-muted-foreground"
                ]
                [ content ]
            ]

        Nothing ->
            []


{-| Renders table headings when columns are configured.
-}
viewHeader : List (Column msg) -> List (Html msg)
viewHeader columns =
    case columns of
        [] ->
            []

        _ ->
            [ thead
                [ attribute "data-slot" "table-header"
                , class "[&_tr]:border-b"
                ]
                [ tr rowAttributes (List.map viewColumn (List.reverse columns)) ]
            ]


{-| Renders a column heading.
-}
viewColumn : Column msg -> Html msg
viewColumn (Column content) =
    th
        [ attribute "data-slot" "table-head"
        , class "h-10 px-2 text-left align-middle font-medium whitespace-nowrap text-foreground [&:has([role=checkbox])]:pr-0 [&>[role=checkbox]]:translate-y-[2px]"
        ]
        [ content ]


{-| Renders the table body.
-}
viewBody : List (Row msg) -> Html msg
viewBody rows =
    tbody
        [ attribute "data-slot" "table-body"
        , class "[&_tr:last-child]:border-0"
        ]
        (List.map viewRow (List.reverse rows))


{-| Renders an optional table footer.
-}
viewFooter : Maybe (Row msg) -> List (Html msg)
viewFooter maybeFooter =
    case maybeFooter of
        Just footer ->
            [ tfoot
                [ attribute "data-slot" "table-footer"
                , class "border-t bg-muted/50 font-medium [&>tr]:last:border-b-0"
                ]
                [ viewRow footer ]
            ]

        Nothing ->
            []


{-| Renders a table row.
-}
viewRow : Row msg -> Html msg
viewRow (Row cells) =
    tr rowAttributes (List.map viewCell (List.reverse cells))


{-| Returns the shared attributes for a table row.
-}
rowAttributes : List (Html.Attribute msg)
rowAttributes =
    [ attribute "data-slot" "table-row"
    , class "border-b transition-colors hover:bg-muted/50 has-aria-expanded:bg-muted/50 data-[state=selected]:bg-muted"
    ]


{-| Renders a table cell.
-}
viewCell : Html msg -> Html msg
viewCell content =
    td
        [ attribute "data-slot" "table-cell"
        , class "p-2 align-middle whitespace-nowrap [&:has([role=checkbox])]:pr-0 [&>[role=checkbox]]:translate-y-[2px]"
        ]
        [ content ]
