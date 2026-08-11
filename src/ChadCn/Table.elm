module ChadCn.Table exposing
    ( Alignment(..), Column, Config, Model, Wrapping(..), new, addColumn, view
    , newColumn, withAlignment, withCellAttributes, withCellRenderer
    , withHeading, withHeadingAttributes, withRowHeading, withWrapping
    , withBodyAttributes, withCaption, withContainerAttributes
    , withHeaderAttributes, withRowAttributes, withTableAttributes
    )

{-| Provides a typed table.

The implementation follows the shadcn Base UI structure and Nova defaults. The
column API adds a typed projection over the upstream structural primitives.

@docs Alignment, Column, Config, Model, Wrapping, new, addColumn, view
@docs newColumn, withAlignment, withCellAttributes, withCellRenderer
@docs withHeading, withHeadingAttributes, withRowHeading, withWrapping
@docs withBodyAttributes, withCaption, withContainerAttributes
@docs withHeaderAttributes, withRowAttributes, withTableAttributes

-}

-- Upstream: https://ui.shadcn.com/r/styles/base-nova/table.json

import Html exposing (Attribute, Html, caption, div, table, tbody, td, th, thead, tr)
import Html.Attributes exposing (attribute, class)
import Html.Attributes.Extra
import Html.Extra
import Maybe.Extra


{-| Describes the caller-owned rows displayed by a table.
-}
type alias Model row =
    List row


{-| Describes a table and its presentation.
-}
type Config row msg
    = Config
        { bodyAttributes : List (Attribute msg)
        , caption : Maybe (Html msg)
        , columns : List (Column row msg)
        , containerAttributes : List (Attribute msg)
        , headerAttributes : List (Attribute msg)
        , rowAttributes : List (Attribute msg)
        , tableAttributes : List (Attribute msg)
        }


{-| Describes a table column and its row projection.
-}
type Column row msg
    = Column
        { alignment : Alignment
        , cellAttributes : List (Attribute msg)
        , cellRenderer : row -> Html msg
        , heading : Html msg
        , headingAttributes : List (Attribute msg)
        , rowHeading : Bool
        , wrapping : Wrapping
        }


{-| Describes horizontal column alignment.
-}
type Alignment
    = Left
    | Center
    | Right


{-| Describes whether data cells preserve content on one line.
-}
type Wrapping
    = NoWrap
    | Wrap


{-| Creates an empty table configuration.
-}
new : Config row msg
new =
    Config
        { bodyAttributes = []
        , caption = Nothing
        , columns = []
        , containerAttributes = []
        , headerAttributes = []
        , rowAttributes = []
        , tableAttributes = []
        }


{-| Creates an empty left-aligned column.
-}
newColumn : Column row msg
newColumn =
    Column
        { alignment = Left
        , cellAttributes = []
        , cellRenderer = always Html.Extra.nothing
        , heading = Html.Extra.nothing
        , headingAttributes = []
        , rowHeading = False
        , wrapping = NoWrap
        }


{-| Adds custom heading content to a column.
-}
withHeading : Html msg -> Column row msg -> Column row msg
withHeading heading (Column column) =
    Column { column | heading = heading }


{-| Adds attributes to a column heading cell.
-}
withHeadingAttributes : List (Attribute msg) -> Column row msg -> Column row msg
withHeadingAttributes attributes (Column column) =
    Column { column | headingAttributes = column.headingAttributes ++ attributes }


{-| Adds a row projection to a column.
-}
withCellRenderer : (row -> Html msg) -> Column row msg -> Column row msg
withCellRenderer cellRenderer (Column column) =
    Column { column | cellRenderer = cellRenderer }


{-| Adds attributes to a column's data cells.
-}
withCellAttributes : List (Attribute msg) -> Column row msg -> Column row msg
withCellAttributes attributes (Column column) =
    Column { column | cellAttributes = column.cellAttributes ++ attributes }


{-| Sets the horizontal alignment of a column.
-}
withAlignment : Alignment -> Column row msg -> Column row msg
withAlignment alignment (Column column) =
    Column { column | alignment = alignment }


{-| Sets whether a column's data cells may wrap.
-}
withWrapping : Wrapping -> Column row msg -> Column row msg
withWrapping wrapping (Column column) =
    Column { column | wrapping = wrapping }


{-| Renders a column's data cells as semantic row headings.
-}
withRowHeading : Column row msg -> Column row msg
withRowHeading (Column column) =
    Column { column | rowHeading = True }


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


{-| Adds attributes to the horizontal overflow container.
-}
withContainerAttributes : List (Attribute msg) -> Config row msg -> Config row msg
withContainerAttributes attributes (Config configuration) =
    Config { configuration | containerAttributes = configuration.containerAttributes ++ attributes }


{-| Adds attributes to the table element.
-}
withTableAttributes : List (Attribute msg) -> Config row msg -> Config row msg
withTableAttributes attributes (Config configuration) =
    Config { configuration | tableAttributes = configuration.tableAttributes ++ attributes }


{-| Adds attributes to the table header.
-}
withHeaderAttributes : List (Attribute msg) -> Config row msg -> Config row msg
withHeaderAttributes attributes (Config configuration) =
    Config { configuration | headerAttributes = configuration.headerAttributes ++ attributes }


{-| Adds attributes to the table body.
-}
withBodyAttributes : List (Attribute msg) -> Config row msg -> Config row msg
withBodyAttributes attributes (Config configuration) =
    Config { configuration | bodyAttributes = configuration.bodyAttributes ++ attributes }


{-| Adds attributes to every table row.
-}
withRowAttributes : List (Attribute msg) -> Config row msg -> Config row msg
withRowAttributes attributes (Config configuration) =
    Config { configuration | rowAttributes = configuration.rowAttributes ++ attributes }


{-| Renders a configured table from caller-owned rows.
-}
view : Model row -> Config row msg -> Html msg
view model (Config configuration) =
    let
        columns =
            List.reverse configuration.columns
    in
    div
        ([ attribute "data-slot" "table-container"
         , class "relative w-full overflow-x-auto"
         ]
            ++ configuration.containerAttributes
        )
        [ table
            ([ attribute "data-slot" "table"
             , class "w-full caption-bottom text-sm"
             ]
                ++ configuration.tableAttributes
            )
            (viewCaption configuration.caption
                ++ viewHeader configuration.headerAttributes configuration.rowAttributes columns
                ++ [ viewBody configuration.bodyAttributes configuration.rowAttributes model columns ]
            )
        ]


{-| Renders an optional table caption.
-}
viewCaption : Maybe (Html msg) -> List (Html msg)
viewCaption maybeCaption =
    maybeCaption
        |> Maybe.map
            (\content ->
                caption
                    [ attribute "data-slot" "table-caption"
                    , class "mt-4 text-sm text-muted-foreground"
                    ]
                    [ content ]
            )
        |> Maybe.Extra.toList


{-| Renders table headings when columns are configured.
-}
viewHeader : List (Attribute msg) -> List (Attribute msg) -> List (Column row msg) -> List (Html msg)
viewHeader headerAttributes rowAttributes columns =
    case columns of
        [] ->
            []

        _ ->
            [ thead
                ([ attribute "data-slot" "table-header" ] ++ headerAttributes)
                [ tr (viewRowAttributes rowAttributes False) (List.map viewColumn columns) ]
            ]


{-| Renders a column heading.
-}
viewColumn : Column row msg -> Html msg
viewColumn (Column column) =
    th
        ([ attribute "data-slot" "table-head"
         , attribute "scope" "col"
         , class "h-10 px-2 align-middle font-medium whitespace-nowrap text-foreground [&:has([role=checkbox])]:pr-0"
         , class (alignmentClass column.alignment)
         ]
            ++ column.headingAttributes
        )
        [ column.heading ]


{-| Renders the table body.
-}
viewBody : List (Attribute msg) -> List (Attribute msg) -> Model row -> List (Column row msg) -> Html msg
viewBody bodyAttributes rowAttributes model columns =
    let
        lastIndex =
            List.length model - 1
    in
    tbody
        ([ attribute "data-slot" "table-body" ] ++ bodyAttributes)
        (List.indexedMap (viewRow rowAttributes lastIndex columns) model)


{-| Renders one model row using the configured columns.
-}
viewRow : List (Attribute msg) -> Int -> List (Column row msg) -> Int -> row -> Html msg
viewRow rowAttributes lastIndex columns index row =
    tr
        (viewRowAttributes rowAttributes (index == lastIndex))
        (List.map (viewCell row) columns)


{-| Returns the shared attributes for a table row.
-}
viewRowAttributes : List (Attribute msg) -> Bool -> List (Attribute msg)
viewRowAttributes attributes isLast =
    [ attribute "data-slot" "table-row"
    , class "border-b transition-colors hover:bg-muted/50 has-aria-expanded:bg-muted/50 data-[state=selected]:bg-muted"
    , Html.Attributes.Extra.attributeIf isLast (class "border-0")
    ]
        ++ attributes


{-| Renders a projected table cell.
-}
viewCell : row -> Column row msg -> Html msg
viewCell row (Column column) =
    let
        attributes =
            [ attribute "data-slot" "table-cell"
            , class "p-2 align-middle [&:has([role=checkbox])]:pr-0"
            , class (wrappingClass column.wrapping)
            , class (alignmentClass column.alignment)
            ]
                ++ column.cellAttributes

        content =
            [ column.cellRenderer row ]
    in
    if column.rowHeading then
        th (attribute "scope" "row" :: attributes) content

    else
        td attributes content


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


{-| Returns the class for a cell wrapping policy.
-}
wrappingClass : Wrapping -> String
wrappingClass wrapping =
    case wrapping of
        NoWrap ->
            "whitespace-nowrap"

        Wrap ->
            "whitespace-normal"
