module ChadCn.Table exposing
    ( Alignment(..)
    , Column
    , Config
    , Model
    , addColumn
    , new
    , newColumn
    , view
    , withAlignment
    , withCaption
    , withCellRenderer
    , withHeading
    )

{-| Provides a reusable table component intended for extraction into a standalone package.
-}

import Html exposing (Html, caption, div, table, tbody, td, text, th, thead, tr)
import Html.Attributes exposing (attribute, class)


{-| Describes the caller-owned rows displayed by a table.
-}
type alias Model row =
    List row


{-| Describes a table and its presentation.
-}
type Config row msg
    = Config
        { caption : Maybe (Html msg)
        , columns : List (Column row msg)
        }


{-| Describes a table column and its row projection.
-}
type Column row msg
    = Column
        { alignment : Alignment
        , cellRenderer : row -> Html msg
        , heading : Html msg
        }


{-| Describes horizontal column alignment.
-}
type Alignment
    = Left
    | Center
    | Right


{-| Creates an empty table configuration.
-}
new : Config row msg
new =
    Config
        { caption = Nothing
        , columns = []
        }


{-| Creates an empty left-aligned column.
-}
newColumn : Column row msg
newColumn =
    Column
        { alignment = Left
        , cellRenderer = always (text "")
        , heading = text ""
        }


{-| Adds custom heading content to a column.
-}
withHeading : Html msg -> Column row msg -> Column row msg
withHeading heading (Column column) =
    Column { column | heading = heading }


{-| Adds a row projection to a column.
-}
withCellRenderer : (row -> Html msg) -> Column row msg -> Column row msg
withCellRenderer cellRenderer (Column column) =
    Column { column | cellRenderer = cellRenderer }


{-| Sets the horizontal alignment of a column.
-}
withAlignment : Alignment -> Column row msg -> Column row msg
withAlignment alignment (Column column) =
    Column { column | alignment = alignment }


{-| Adds a configured column to a table.
-}
addColumn : Column row msg -> Config row msg -> Config row msg
addColumn column (Config configuration) =
    Config { configuration | columns = column :: configuration.columns }


{-| Adds a caption to a table.
-}
withCaption : Html msg -> Config row msg -> Config row msg
withCaption tableCaption (Config configuration) =
    Config { configuration | caption = Just tableCaption }


{-| Renders a configured table from caller-owned rows.
-}
view : Model row -> Config row msg -> Html msg
view model (Config configuration) =
    let
        columns =
            List.reverse configuration.columns
    in
    div
        [ attribute "data-slot" "table-container"
        , class "relative w-full overflow-x-auto"
        ]
        [ table
            [ attribute "data-slot" "table"
            , class "w-full caption-bottom text-sm"
            ]
            (viewCaption configuration.caption
                ++ viewHeader columns
                ++ [ viewBody model columns ]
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
viewHeader : List (Column row msg) -> List (Html msg)
viewHeader columns =
    case columns of
        [] ->
            []

        _ ->
            [ thead
                [ attribute "data-slot" "table-header"
                , class "[&_tr]:border-b"
                ]
                [ tr rowAttributes (List.map viewColumn columns) ]
            ]


{-| Renders a column heading.
-}
viewColumn : Column row msg -> Html msg
viewColumn (Column column) =
    th
        [ attribute "data-slot" "table-head"
        , class "h-10 px-2 align-middle font-medium whitespace-nowrap text-foreground [&:has([role=checkbox])]:pr-0 [&>[role=checkbox]]:translate-y-[2px]"
        , class (alignmentClass column.alignment)
        ]
        [ column.heading ]


{-| Renders the table body.
-}
viewBody : Model row -> List (Column row msg) -> Html msg
viewBody model columns =
    tbody
        [ attribute "data-slot" "table-body"
        , class "[&_tr:last-child]:border-0"
        ]
        (List.map (viewRow columns) model)


{-| Renders one model row using the configured columns.
-}
viewRow : List (Column row msg) -> row -> Html msg
viewRow columns row =
    tr rowAttributes (List.map (viewCell row) columns)


{-| Returns the shared attributes for a table row.
-}
rowAttributes : List (Html.Attribute msg)
rowAttributes =
    [ attribute "data-slot" "table-row"
    , class "border-b transition-colors hover:bg-muted/50 has-aria-expanded:bg-muted/50 data-[state=selected]:bg-muted"
    ]


{-| Renders a projected table cell.
-}
viewCell : row -> Column row msg -> Html msg
viewCell row (Column column) =
    td
        [ attribute "data-slot" "table-cell"
        , class "p-2 align-middle whitespace-nowrap [&:has([role=checkbox])]:pr-0 [&>[role=checkbox]]:translate-y-[2px]"
        , class (alignmentClass column.alignment)
        ]
        [ column.cellRenderer row ]


{-| Returns the class for a horizontal alignment.
-}
alignmentClass : Alignment -> String
alignmentClass alignment =
    case alignment of
        Left ->
            "text-left"

        Center ->
            "text-center"

        Right ->
            "text-right"
