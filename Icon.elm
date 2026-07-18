module ChadCn.Icon exposing (Icon(..), render, renderWith)

{-| Provides the abstract icon vocabulary used by shadcn/ui.

The constructors are derived from every Lucide icon placeholder in the
shadcn/ui registry. Callers should treat these values as abstract shadcn icons,
not as Lucide-specific values. Every icon currently renders using Lucide
0.474.0 SVG geometry. A future implementation may map the same values to
another icon library supported by shadcn/ui.

Catalog source: shadcn/ui commit `d28738b183c5eaa69d8d540826e450f30d39ab6c`.

@docs Icon, render, renderWith

-}

import Html.Attributes as HtmlAttributes
import Svg exposing (Attribute, Svg, circle, ellipse, line, path, polyline, rect, svg)
import Svg.Attributes as SvgAttributes


{-| Identifies an icon used by shadcn/ui independently of its rendered library.
-}
type Icon
    = Activity
    | AlertCircle
    | AlertTriangle
    | AppWindow
    | Archive
    | ArchiveX
    | ArrowDown
    | ArrowLeft
    | ArrowLeftCircle
    | ArrowLeftRight
    | ArrowRight
    | ArrowUp
    | ArrowUpRight
    | AudioLines
    | BadgeCheck
    | Bell
    | Blocks
    | Bluetooth
    | Bold
    | BookOpen
    | Bookmark
    | Bot
    | Brain
    | Building2
    | Calculator
    | Calendar
    | Camera
    | Captions
    | Car
    | ChartBar
    | ChartLine
    | ChartPie
    | Check
    | CheckCircle2
    | ChevronDown
    | ChevronLeft
    | ChevronRight
    | ChevronUp
    | ChevronsLeft
    | ChevronsRight
    | ChevronsUpDown
    | CircleAlert
    | CircleCheck
    | CircleDashed
    | CircleHelp
    | CirclePlus
    | CircleUser
    | CircleUserRound
    | ClipboardPaste
    | Clock
    | Clock2
    | Cloud
    | Code
    | Coffee
    | Columns3
    | Command
    | Container
    | Copy
    | CornerUpLeft
    | CornerUpRight
    | CreditCard
    | Database
    | Download
    | EllipsisVertical
    | ExternalLink
    | Eye
    | EyeOff
    | File
    | FileArchive
    | FileBarChart
    | FileChartColumn
    | FileCode
    | FileSearch
    | FileText
    | FileWarning
    | FlipHorizontal
    | FlipVertical
    | Folder
    | FolderOpen
    | FolderPlus
    | FolderSearch
    | Frame
    | GalleryVerticalEnd
    | Gauge
    | GitBranch
    | Globe
    | GripVertical
    | Heart
    | HelpCircle
    | Home
    | Image
    | Inbox
    | Info
    | Italic
    | Keyboard
    | Languages
    | Layout
    | LayoutDashboard
    | LayoutGrid
    | LifeBuoy
    | Link
    | List
    | Loader
    | Loader2
    | Lock
    | LockKeyhole
    | LogOut
    | Mail
    | Map
    | Maximize
    | Menu
    | MessageCircle
    | MessageCircleQuestion
    | MessageSquare
    | Mic
    | Minimize
    | Minus
    | Monitor
    | Moon
    | MoreHorizontal
    | MoreVertical
    | OctagonX
    | Paintbrush
    | Palette
    | PanelLeft
    | Paperclip
    | Pencil
    | PieChart
    | Plus
    | PlusCircle
    | Presentation
    | Radio
    | RefreshCcw
    | RefreshCw
    | Repeat
    | RotateCw
    | Save
    | Scissors
    | Search
    | Send
    | Server
    | Settings
    | Settings2
    | Share
    | Shield
    | ShoppingBag
    | ShoppingCart
    | Smile
    | Sparkles
    | Square
    | Star
    | StarOff
    | StopCircle
    | Sun
    | Table
    | Target
    | Terminal
    | TerminalSquare
    | Thermometer
    | ThumbsDown
    | ThumbsUp
    | Timer
    | Trash
    | Trash2
    | TrendingDown
    | TrendingUp
    | TriangleAlert
    | Tv
    | Underline
    | UploadCloud
    | User
    | UserRoundX
    | Users
    | Video
    | Volume2
    | VolumeOff
    | VolumeX
    | Wallet
    | X
    | Zap
    | ZoomIn
    | ZoomOut


{-| Renders an icon with its default SVG attributes.

Icons are decorative by default and inherit their stroke color from surrounding
text.

-}
render : Icon -> Svg msg
render =
    renderWith []


{-| Renders an icon with additional SVG attributes.

Additional attributes are applied after the defaults so callers can set sizing,
classes, and contextual data attributes.

-}
renderWith : List (Attribute msg) -> Icon -> Svg msg
renderWith attributes icon =
    svg
        ([ HtmlAttributes.attribute "aria-hidden" "true"
         , HtmlAttributes.attribute "focusable" "false"
         , SvgAttributes.fill "none"
         , SvgAttributes.height "24"
         , SvgAttributes.stroke "currentColor"
         , SvgAttributes.strokeLinecap "round"
         , SvgAttributes.strokeLinejoin "round"
         , SvgAttributes.strokeWidth "2"
         , SvgAttributes.viewBox "0 0 24 24"
         , SvgAttributes.width "24"
         ]
            ++ attributes
        )
        (iconNodes icon)


{-| Returns the Lucide SVG nodes for an abstract icon.
-}
iconNodes : Icon -> List (Svg msg)
iconNodes icon =
    case icon of
        Activity ->
            [ path
                [ SvgAttributes.d "M22 12h-2.48a2 2 0 0 0-1.93 1.46l-2.35 8.36a.25.25 0 0 1-.48 0L9.24 2.18a.25.25 0 0 0-.48 0l-2.35 8.36A2 2 0 0 1 4.49 12H2"
                ]
                []
            ]

        AlertCircle ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12"
                , SvgAttributes.y1 "8"
                , SvgAttributes.y2 "12"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12.01"
                , SvgAttributes.y1 "16"
                , SvgAttributes.y2 "16"
                ]
                []
            ]

        AlertTriangle ->
            [ path
                [ SvgAttributes.d "m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3"
                ]
                []
            , path
                [ SvgAttributes.d "M12 9v4"
                ]
                []
            , path
                [ SvgAttributes.d "M12 17h.01"
                ]
                []
            ]

        AppWindow ->
            [ rect
                [ SvgAttributes.x "2"
                , SvgAttributes.y "4"
                , SvgAttributes.width "20"
                , SvgAttributes.height "16"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M10 4v4"
                ]
                []
            , path
                [ SvgAttributes.d "M2 8h20"
                ]
                []
            , path
                [ SvgAttributes.d "M6 4v4"
                ]
                []
            ]

        Archive ->
            [ rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "5"
                , SvgAttributes.x "2"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "1"
                ]
                []
            , path
                [ SvgAttributes.d "M4 8v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8"
                ]
                []
            , path
                [ SvgAttributes.d "M10 12h4"
                ]
                []
            ]

        ArchiveX ->
            [ rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "5"
                , SvgAttributes.x "2"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "1"
                ]
                []
            , path
                [ SvgAttributes.d "M4 8v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8"
                ]
                []
            , path
                [ SvgAttributes.d "m9.5 17 5-5"
                ]
                []
            , path
                [ SvgAttributes.d "m9.5 12 5 5"
                ]
                []
            ]

        ArrowDown ->
            [ path
                [ SvgAttributes.d "M12 5v14"
                ]
                []
            , path
                [ SvgAttributes.d "m19 12-7 7-7-7"
                ]
                []
            ]

        ArrowLeft ->
            [ path
                [ SvgAttributes.d "m12 19-7-7 7-7"
                ]
                []
            , path
                [ SvgAttributes.d "M19 12H5"
                ]
                []
            ]

        ArrowLeftCircle ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M16 12H8"
                ]
                []
            , path
                [ SvgAttributes.d "m12 8-4 4 4 4"
                ]
                []
            ]

        ArrowLeftRight ->
            [ path
                [ SvgAttributes.d "M8 3 4 7l4 4"
                ]
                []
            , path
                [ SvgAttributes.d "M4 7h16"
                ]
                []
            , path
                [ SvgAttributes.d "m16 21 4-4-4-4"
                ]
                []
            , path
                [ SvgAttributes.d "M20 17H4"
                ]
                []
            ]

        ArrowRight ->
            [ path
                [ SvgAttributes.d "M5 12h14"
                ]
                []
            , path
                [ SvgAttributes.d "m12 5 7 7-7 7"
                ]
                []
            ]

        ArrowUp ->
            [ path
                [ SvgAttributes.d "m5 12 7-7 7 7"
                ]
                []
            , path
                [ SvgAttributes.d "M12 19V5"
                ]
                []
            ]

        ArrowUpRight ->
            [ path
                [ SvgAttributes.d "M7 7h10v10"
                ]
                []
            , path
                [ SvgAttributes.d "M7 17 17 7"
                ]
                []
            ]

        AudioLines ->
            [ path
                [ SvgAttributes.d "M2 10v3"
                ]
                []
            , path
                [ SvgAttributes.d "M6 6v11"
                ]
                []
            , path
                [ SvgAttributes.d "M10 3v18"
                ]
                []
            , path
                [ SvgAttributes.d "M14 8v7"
                ]
                []
            , path
                [ SvgAttributes.d "M18 5v13"
                ]
                []
            , path
                [ SvgAttributes.d "M22 10v3"
                ]
                []
            ]

        BadgeCheck ->
            [ path
                [ SvgAttributes.d "M3.85 8.62a4 4 0 0 1 4.78-4.77 4 4 0 0 1 6.74 0 4 4 0 0 1 4.78 4.78 4 4 0 0 1 0 6.74 4 4 0 0 1-4.77 4.78 4 4 0 0 1-6.75 0 4 4 0 0 1-4.78-4.77 4 4 0 0 1 0-6.76Z"
                ]
                []
            , path
                [ SvgAttributes.d "m9 12 2 2 4-4"
                ]
                []
            ]

        Bell ->
            [ path
                [ SvgAttributes.d "M10.268 21a2 2 0 0 0 3.464 0"
                ]
                []
            , path
                [ SvgAttributes.d "M3.262 15.326A1 1 0 0 0 4 17h16a1 1 0 0 0 .74-1.673C19.41 13.956 18 12.499 18 8A6 6 0 0 0 6 8c0 4.499-1.411 5.956-2.738 7.326"
                ]
                []
            ]

        Blocks ->
            [ rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "7"
                , SvgAttributes.x "14"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "1"
                ]
                []
            , path
                [ SvgAttributes.d "M10 21V8a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-5a1 1 0 0 0-1-1H3"
                ]
                []
            ]

        Bluetooth ->
            [ path
                [ SvgAttributes.d "m7 7 10 10-5 5V2l5 5L7 17"
                ]
                []
            ]

        Bold ->
            [ path
                [ SvgAttributes.d "M6 12h9a4 4 0 0 1 0 8H7a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h7a4 4 0 0 1 0 8"
                ]
                []
            ]

        BookOpen ->
            [ path
                [ SvgAttributes.d "M12 7v14"
                ]
                []
            , path
                [ SvgAttributes.d "M3 18a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3z"
                ]
                []
            ]

        Bookmark ->
            [ path
                [ SvgAttributes.d "m19 21-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v16z"
                ]
                []
            ]

        Bot ->
            [ path
                [ SvgAttributes.d "M12 8V4H8"
                ]
                []
            , rect
                [ SvgAttributes.width "16"
                , SvgAttributes.height "12"
                , SvgAttributes.x "4"
                , SvgAttributes.y "8"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M2 14h2"
                ]
                []
            , path
                [ SvgAttributes.d "M20 14h2"
                ]
                []
            , path
                [ SvgAttributes.d "M15 13v2"
                ]
                []
            , path
                [ SvgAttributes.d "M9 13v2"
                ]
                []
            ]

        Brain ->
            [ path
                [ SvgAttributes.d "M12 5a3 3 0 1 0-5.997.125 4 4 0 0 0-2.526 5.77 4 4 0 0 0 .556 6.588A4 4 0 1 0 12 18Z"
                ]
                []
            , path
                [ SvgAttributes.d "M12 5a3 3 0 1 1 5.997.125 4 4 0 0 1 2.526 5.77 4 4 0 0 1-.556 6.588A4 4 0 1 1 12 18Z"
                ]
                []
            , path
                [ SvgAttributes.d "M15 13a4.5 4.5 0 0 1-3-4 4.5 4.5 0 0 1-3 4"
                ]
                []
            , path
                [ SvgAttributes.d "M17.599 6.5a3 3 0 0 0 .399-1.375"
                ]
                []
            , path
                [ SvgAttributes.d "M6.003 5.125A3 3 0 0 0 6.401 6.5"
                ]
                []
            , path
                [ SvgAttributes.d "M3.477 10.896a4 4 0 0 1 .585-.396"
                ]
                []
            , path
                [ SvgAttributes.d "M19.938 10.5a4 4 0 0 1 .585.396"
                ]
                []
            , path
                [ SvgAttributes.d "M6 18a4 4 0 0 1-1.967-.516"
                ]
                []
            , path
                [ SvgAttributes.d "M19.967 17.484A4 4 0 0 1 18 18"
                ]
                []
            ]

        Building2 ->
            [ path
                [ SvgAttributes.d "M6 22V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v18Z"
                ]
                []
            , path
                [ SvgAttributes.d "M6 12H4a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h2"
                ]
                []
            , path
                [ SvgAttributes.d "M18 9h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-2"
                ]
                []
            , path
                [ SvgAttributes.d "M10 6h4"
                ]
                []
            , path
                [ SvgAttributes.d "M10 10h4"
                ]
                []
            , path
                [ SvgAttributes.d "M10 14h4"
                ]
                []
            , path
                [ SvgAttributes.d "M10 18h4"
                ]
                []
            ]

        Calculator ->
            [ rect
                [ SvgAttributes.width "16"
                , SvgAttributes.height "20"
                , SvgAttributes.x "4"
                , SvgAttributes.y "2"
                , SvgAttributes.rx "2"
                ]
                []
            , line
                [ SvgAttributes.x1 "8"
                , SvgAttributes.x2 "16"
                , SvgAttributes.y1 "6"
                , SvgAttributes.y2 "6"
                ]
                []
            , line
                [ SvgAttributes.x1 "16"
                , SvgAttributes.x2 "16"
                , SvgAttributes.y1 "14"
                , SvgAttributes.y2 "18"
                ]
                []
            , path
                [ SvgAttributes.d "M16 10h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M12 10h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M8 10h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M12 14h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M8 14h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M12 18h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M8 18h.01"
                ]
                []
            ]

        Calendar ->
            [ path
                [ SvgAttributes.d "M8 2v4"
                ]
                []
            , path
                [ SvgAttributes.d "M16 2v4"
                ]
                []
            , rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "4"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M3 10h18"
                ]
                []
            ]

        Camera ->
            [ path
                [ SvgAttributes.d "M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "13"
                , SvgAttributes.r "3"
                ]
                []
            ]

        Captions ->
            [ rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "14"
                , SvgAttributes.x "3"
                , SvgAttributes.y "5"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            , path
                [ SvgAttributes.d "M7 15h4M15 15h2M7 11h2M13 11h4"
                ]
                []
            ]

        Car ->
            [ path
                [ SvgAttributes.d "M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9C18.7 10.6 16 10 16 10s-1.3-1.4-2.2-2.3c-.5-.4-1.1-.7-1.8-.7H5c-.6 0-1.1.4-1.4.9l-1.4 2.9A3.7 3.7 0 0 0 2 12v4c0 .6.4 1 1 1h2"
                ]
                []
            , circle
                [ SvgAttributes.cx "7"
                , SvgAttributes.cy "17"
                , SvgAttributes.r "2"
                ]
                []
            , path
                [ SvgAttributes.d "M9 17h6"
                ]
                []
            , circle
                [ SvgAttributes.cx "17"
                , SvgAttributes.cy "17"
                , SvgAttributes.r "2"
                ]
                []
            ]

        ChartBar ->
            [ path
                [ SvgAttributes.d "M3 3v16a2 2 0 0 0 2 2h16"
                ]
                []
            , path
                [ SvgAttributes.d "M7 16h8"
                ]
                []
            , path
                [ SvgAttributes.d "M7 11h12"
                ]
                []
            , path
                [ SvgAttributes.d "M7 6h3"
                ]
                []
            ]

        ChartLine ->
            [ path
                [ SvgAttributes.d "M3 3v16a2 2 0 0 0 2 2h16"
                ]
                []
            , path
                [ SvgAttributes.d "m19 9-5 5-4-4-3 3"
                ]
                []
            ]

        ChartPie ->
            [ path
                [ SvgAttributes.d "M21 12c.552 0 1.005-.449.95-.998a10 10 0 0 0-8.953-8.951c-.55-.055-.998.398-.998.95v8a1 1 0 0 0 1 1z"
                ]
                []
            , path
                [ SvgAttributes.d "M21.21 15.89A10 10 0 1 1 8 2.83"
                ]
                []
            ]

        Check ->
            [ path
                [ SvgAttributes.d "M20 6 9 17l-5-5"
                ]
                []
            ]

        CheckCircle2 ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "m9 12 2 2 4-4"
                ]
                []
            ]

        ChevronDown ->
            [ path
                [ SvgAttributes.d "m6 9 6 6 6-6"
                ]
                []
            ]

        ChevronLeft ->
            [ path
                [ SvgAttributes.d "m15 18-6-6 6-6"
                ]
                []
            ]

        ChevronRight ->
            [ path
                [ SvgAttributes.d "m9 18 6-6-6-6"
                ]
                []
            ]

        ChevronUp ->
            [ path
                [ SvgAttributes.d "m18 15-6-6-6 6"
                ]
                []
            ]

        ChevronsLeft ->
            [ path
                [ SvgAttributes.d "m11 17-5-5 5-5"
                ]
                []
            , path
                [ SvgAttributes.d "m18 17-5-5 5-5"
                ]
                []
            ]

        ChevronsRight ->
            [ path
                [ SvgAttributes.d "m6 17 5-5-5-5"
                ]
                []
            , path
                [ SvgAttributes.d "m13 17 5-5-5-5"
                ]
                []
            ]

        ChevronsUpDown ->
            [ path
                [ SvgAttributes.d "m7 15 5 5 5-5"
                ]
                []
            , path
                [ SvgAttributes.d "m7 9 5-5 5 5"
                ]
                []
            ]

        CircleAlert ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12"
                , SvgAttributes.y1 "8"
                , SvgAttributes.y2 "12"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12.01"
                , SvgAttributes.y1 "16"
                , SvgAttributes.y2 "16"
                ]
                []
            ]

        CircleCheck ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "m9 12 2 2 4-4"
                ]
                []
            ]

        CircleDashed ->
            [ path
                [ SvgAttributes.d "M10.1 2.182a10 10 0 0 1 3.8 0"
                ]
                []
            , path
                [ SvgAttributes.d "M13.9 21.818a10 10 0 0 1-3.8 0"
                ]
                []
            , path
                [ SvgAttributes.d "M17.609 3.721a10 10 0 0 1 2.69 2.7"
                ]
                []
            , path
                [ SvgAttributes.d "M2.182 13.9a10 10 0 0 1 0-3.8"
                ]
                []
            , path
                [ SvgAttributes.d "M20.279 17.609a10 10 0 0 1-2.7 2.69"
                ]
                []
            , path
                [ SvgAttributes.d "M21.818 10.1a10 10 0 0 1 0 3.8"
                ]
                []
            , path
                [ SvgAttributes.d "M3.721 6.391a10 10 0 0 1 2.7-2.69"
                ]
                []
            , path
                [ SvgAttributes.d "M6.391 20.279a10 10 0 0 1-2.69-2.7"
                ]
                []
            ]

        CircleHelp ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"
                ]
                []
            , path
                [ SvgAttributes.d "M12 17h.01"
                ]
                []
            ]

        CirclePlus ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M8 12h8"
                ]
                []
            , path
                [ SvgAttributes.d "M12 8v8"
                ]
                []
            ]

        CircleUser ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "10"
                , SvgAttributes.r "3"
                ]
                []
            , path
                [ SvgAttributes.d "M7 20.662V19a2 2 0 0 1 2-2h6a2 2 0 0 1 2 2v1.662"
                ]
                []
            ]

        CircleUserRound ->
            [ path
                [ SvgAttributes.d "M18 20a6 6 0 0 0-12 0"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "10"
                , SvgAttributes.r "4"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            ]

        ClipboardPaste ->
            [ path
                [ SvgAttributes.d "M15 2H9a1 1 0 0 0-1 1v2c0 .6.4 1 1 1h6c.6 0 1-.4 1-1V3c0-.6-.4-1-1-1Z"
                ]
                []
            , path
                [ SvgAttributes.d "M8 4H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2M16 4h2a2 2 0 0 1 2 2v2M11 14h10"
                ]
                []
            , path
                [ SvgAttributes.d "m17 10 4 4-4 4"
                ]
                []
            ]

        Clock ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , polyline
                [ SvgAttributes.points "12 6 12 12 16 14"
                ]
                []
            ]

        Clock2 ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , polyline
                [ SvgAttributes.points "12 6 12 12 16 10"
                ]
                []
            ]

        Cloud ->
            [ path
                [ SvgAttributes.d "M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"
                ]
                []
            ]

        Code ->
            [ polyline
                [ SvgAttributes.points "16 18 22 12 16 6"
                ]
                []
            , polyline
                [ SvgAttributes.points "8 6 2 12 8 18"
                ]
                []
            ]

        Coffee ->
            [ path
                [ SvgAttributes.d "M10 2v2"
                ]
                []
            , path
                [ SvgAttributes.d "M14 2v2"
                ]
                []
            , path
                [ SvgAttributes.d "M16 8a1 1 0 0 1 1 1v8a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V9a1 1 0 0 1 1-1h14a4 4 0 1 1 0 8h-1"
                ]
                []
            , path
                [ SvgAttributes.d "M6 2v2"
                ]
                []
            ]

        Columns3 ->
            [ rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M9 3v18"
                ]
                []
            , path
                [ SvgAttributes.d "M15 3v18"
                ]
                []
            ]

        Command ->
            [ path
                [ SvgAttributes.d "M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3"
                ]
                []
            ]

        Container ->
            [ path
                [ SvgAttributes.d "M22 7.7c0-.6-.4-1.2-.8-1.5l-6.3-3.9a1.72 1.72 0 0 0-1.7 0l-10.3 6c-.5.2-.9.8-.9 1.4v6.6c0 .5.4 1.2.8 1.5l6.3 3.9a1.72 1.72 0 0 0 1.7 0l10.3-6c.5-.3.9-1 .9-1.5Z"
                ]
                []
            , path
                [ SvgAttributes.d "M10 21.9V14L2.1 9.1"
                ]
                []
            , path
                [ SvgAttributes.d "m10 14 11.9-6.9"
                ]
                []
            , path
                [ SvgAttributes.d "M14 19.8v-8.1"
                ]
                []
            , path
                [ SvgAttributes.d "M18 17.5V9.4"
                ]
                []
            ]

        Copy ->
            [ rect
                [ SvgAttributes.width "14"
                , SvgAttributes.height "14"
                , SvgAttributes.x "8"
                , SvgAttributes.y "8"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            , path
                [ SvgAttributes.d "M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"
                ]
                []
            ]

        CornerUpLeft ->
            [ polyline
                [ SvgAttributes.points "9 14 4 9 9 4"
                ]
                []
            , path
                [ SvgAttributes.d "M20 20v-7a4 4 0 0 0-4-4H4"
                ]
                []
            ]

        CornerUpRight ->
            [ polyline
                [ SvgAttributes.points "15 14 20 9 15 4"
                ]
                []
            , path
                [ SvgAttributes.d "M4 20v-7a4 4 0 0 1 4-4h12"
                ]
                []
            ]

        CreditCard ->
            [ rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "14"
                , SvgAttributes.x "2"
                , SvgAttributes.y "5"
                , SvgAttributes.rx "2"
                ]
                []
            , line
                [ SvgAttributes.x1 "2"
                , SvgAttributes.x2 "22"
                , SvgAttributes.y1 "10"
                , SvgAttributes.y2 "10"
                ]
                []
            ]

        Database ->
            [ ellipse
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "5"
                , SvgAttributes.rx "9"
                , SvgAttributes.ry "3"
                ]
                []
            , path
                [ SvgAttributes.d "M3 5V19A9 3 0 0 0 21 19V5"
                ]
                []
            , path
                [ SvgAttributes.d "M3 12A9 3 0 0 0 21 12"
                ]
                []
            ]

        Download ->
            [ path
                [ SvgAttributes.d "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"
                ]
                []
            , polyline
                [ SvgAttributes.points "7 10 12 15 17 10"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12"
                , SvgAttributes.y1 "15"
                , SvgAttributes.y2 "3"
                ]
                []
            ]

        EllipsisVertical ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "5"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "19"
                , SvgAttributes.r "1"
                ]
                []
            ]

        ExternalLink ->
            [ path
                [ SvgAttributes.d "M15 3h6v6"
                ]
                []
            , path
                [ SvgAttributes.d "M10 14 21 3"
                ]
                []
            , path
                [ SvgAttributes.d "M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"
                ]
                []
            ]

        Eye ->
            [ path
                [ SvgAttributes.d "M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "3"
                ]
                []
            ]

        EyeOff ->
            [ path
                [ SvgAttributes.d "M10.733 5.076a10.744 10.744 0 0 1 11.205 6.575 1 1 0 0 1 0 .696 10.747 10.747 0 0 1-1.444 2.49"
                ]
                []
            , path
                [ SvgAttributes.d "M14.084 14.158a3 3 0 0 1-4.242-4.242"
                ]
                []
            , path
                [ SvgAttributes.d "M17.479 17.499a10.75 10.75 0 0 1-15.417-5.151 1 1 0 0 1 0-.696 10.75 10.75 0 0 1 4.446-5.143"
                ]
                []
            , path
                [ SvgAttributes.d "m2 2 20 20"
                ]
                []
            ]

        File ->
            [ path
                [ SvgAttributes.d "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"
                ]
                []
            , path
                [ SvgAttributes.d "M14 2v4a2 2 0 0 0 2 2h4"
                ]
                []
            ]

        FileArchive ->
            [ path
                [ SvgAttributes.d "M10 12v-1"
                ]
                []
            , path
                [ SvgAttributes.d "M10 18v-2"
                ]
                []
            , path
                [ SvgAttributes.d "M10 7V6"
                ]
                []
            , path
                [ SvgAttributes.d "M14 2v4a2 2 0 0 0 2 2h4"
                ]
                []
            , path
                [ SvgAttributes.d "M15.5 22H18a2 2 0 0 0 2-2V7l-5-5H6a2 2 0 0 0-2 2v16a2 2 0 0 0 .274 1.01"
                ]
                []
            , circle
                [ SvgAttributes.cx "10"
                , SvgAttributes.cy "20"
                , SvgAttributes.r "2"
                ]
                []
            ]

        FileBarChart ->
            [ path
                [ SvgAttributes.d "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"
                ]
                []
            , path
                [ SvgAttributes.d "M14 2v4a2 2 0 0 0 2 2h4"
                ]
                []
            , path
                [ SvgAttributes.d "M8 18v-2"
                ]
                []
            , path
                [ SvgAttributes.d "M12 18v-4"
                ]
                []
            , path
                [ SvgAttributes.d "M16 18v-6"
                ]
                []
            ]

        FileChartColumn ->
            [ path
                [ SvgAttributes.d "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"
                ]
                []
            , path
                [ SvgAttributes.d "M14 2v4a2 2 0 0 0 2 2h4"
                ]
                []
            , path
                [ SvgAttributes.d "M8 18v-1"
                ]
                []
            , path
                [ SvgAttributes.d "M12 18v-6"
                ]
                []
            , path
                [ SvgAttributes.d "M16 18v-3"
                ]
                []
            ]

        FileCode ->
            [ path
                [ SvgAttributes.d "M10 12.5 8 15l2 2.5"
                ]
                []
            , path
                [ SvgAttributes.d "m14 12.5 2 2.5-2 2.5"
                ]
                []
            , path
                [ SvgAttributes.d "M14 2v4a2 2 0 0 0 2 2h4"
                ]
                []
            , path
                [ SvgAttributes.d "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z"
                ]
                []
            ]

        FileSearch ->
            [ path
                [ SvgAttributes.d "M14 2v4a2 2 0 0 0 2 2h4"
                ]
                []
            , path
                [ SvgAttributes.d "M4.268 21a2 2 0 0 0 1.727 1H18a2 2 0 0 0 2-2V7l-5-5H6a2 2 0 0 0-2 2v3"
                ]
                []
            , path
                [ SvgAttributes.d "m9 18-1.5-1.5"
                ]
                []
            , circle
                [ SvgAttributes.cx "5"
                , SvgAttributes.cy "14"
                , SvgAttributes.r "3"
                ]
                []
            ]

        FileText ->
            [ path
                [ SvgAttributes.d "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"
                ]
                []
            , path
                [ SvgAttributes.d "M14 2v4a2 2 0 0 0 2 2h4"
                ]
                []
            , path
                [ SvgAttributes.d "M10 9H8"
                ]
                []
            , path
                [ SvgAttributes.d "M16 13H8"
                ]
                []
            , path
                [ SvgAttributes.d "M16 17H8"
                ]
                []
            ]

        FileWarning ->
            [ path
                [ SvgAttributes.d "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"
                ]
                []
            , path
                [ SvgAttributes.d "M12 9v4"
                ]
                []
            , path
                [ SvgAttributes.d "M12 17h.01"
                ]
                []
            ]

        FlipHorizontal ->
            [ path
                [ SvgAttributes.d "M8 3H5a2 2 0 0 0-2 2v14c0 1.1.9 2 2 2h3"
                ]
                []
            , path
                [ SvgAttributes.d "M16 3h3a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-3"
                ]
                []
            , path
                [ SvgAttributes.d "M12 20v2"
                ]
                []
            , path
                [ SvgAttributes.d "M12 14v2"
                ]
                []
            , path
                [ SvgAttributes.d "M12 8v2"
                ]
                []
            , path
                [ SvgAttributes.d "M12 2v2"
                ]
                []
            ]

        FlipVertical ->
            [ path
                [ SvgAttributes.d "M21 8V5a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v3"
                ]
                []
            , path
                [ SvgAttributes.d "M21 16v3a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-3"
                ]
                []
            , path
                [ SvgAttributes.d "M4 12H2"
                ]
                []
            , path
                [ SvgAttributes.d "M10 12H8"
                ]
                []
            , path
                [ SvgAttributes.d "M16 12h-2"
                ]
                []
            , path
                [ SvgAttributes.d "M22 12h-2"
                ]
                []
            ]

        Folder ->
            [ path
                [ SvgAttributes.d "M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2Z"
                ]
                []
            ]

        FolderOpen ->
            [ path
                [ SvgAttributes.d "m6 14 1.5-2.9A2 2 0 0 1 9.24 10H20a2 2 0 0 1 1.94 2.5l-1.54 6a2 2 0 0 1-1.95 1.5H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h3.9a2 2 0 0 1 1.69.9l.81 1.2a2 2 0 0 0 1.67.9H18a2 2 0 0 1 2 2v2"
                ]
                []
            ]

        FolderPlus ->
            [ path
                [ SvgAttributes.d "M12 10v6"
                ]
                []
            , path
                [ SvgAttributes.d "M9 13h6"
                ]
                []
            , path
                [ SvgAttributes.d "M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2Z"
                ]
                []
            ]

        FolderSearch ->
            [ path
                [ SvgAttributes.d "M10.7 20H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h3.9a2 2 0 0 1 1.69.9l.81 1.2a2 2 0 0 0 1.67.9H20a2 2 0 0 1 2 2v4.1"
                ]
                []
            , path
                [ SvgAttributes.d "m21 21-1.9-1.9"
                ]
                []
            , circle
                [ SvgAttributes.cx "17"
                , SvgAttributes.cy "17"
                , SvgAttributes.r "3"
                ]
                []
            ]

        Frame ->
            [ line
                [ SvgAttributes.x1 "22"
                , SvgAttributes.x2 "2"
                , SvgAttributes.y1 "6"
                , SvgAttributes.y2 "6"
                ]
                []
            , line
                [ SvgAttributes.x1 "22"
                , SvgAttributes.x2 "2"
                , SvgAttributes.y1 "18"
                , SvgAttributes.y2 "18"
                ]
                []
            , line
                [ SvgAttributes.x1 "6"
                , SvgAttributes.x2 "6"
                , SvgAttributes.y1 "2"
                , SvgAttributes.y2 "22"
                ]
                []
            , line
                [ SvgAttributes.x1 "18"
                , SvgAttributes.x2 "18"
                , SvgAttributes.y1 "2"
                , SvgAttributes.y2 "22"
                ]
                []
            ]

        GalleryVerticalEnd ->
            [ path
                [ SvgAttributes.d "M7 2h10"
                ]
                []
            , path
                [ SvgAttributes.d "M5 6h14"
                ]
                []
            , rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "12"
                , SvgAttributes.x "3"
                , SvgAttributes.y "10"
                , SvgAttributes.rx "2"
                ]
                []
            ]

        Gauge ->
            [ path
                [ SvgAttributes.d "m12 14 4-4"
                ]
                []
            , path
                [ SvgAttributes.d "M3.34 19a10 10 0 1 1 17.32 0"
                ]
                []
            ]

        GitBranch ->
            [ line
                [ SvgAttributes.x1 "6"
                , SvgAttributes.x2 "6"
                , SvgAttributes.y1 "3"
                , SvgAttributes.y2 "15"
                ]
                []
            , circle
                [ SvgAttributes.cx "18"
                , SvgAttributes.cy "6"
                , SvgAttributes.r "3"
                ]
                []
            , circle
                [ SvgAttributes.cx "6"
                , SvgAttributes.cy "18"
                , SvgAttributes.r "3"
                ]
                []
            , path
                [ SvgAttributes.d "M18 9a9 9 0 0 1-9 9"
                ]
                []
            ]

        Globe ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20"
                ]
                []
            , path
                [ SvgAttributes.d "M2 12h20"
                ]
                []
            ]

        GripVertical ->
            [ circle
                [ SvgAttributes.cx "9"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "9"
                , SvgAttributes.cy "5"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "9"
                , SvgAttributes.cy "19"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "15"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "15"
                , SvgAttributes.cy "5"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "15"
                , SvgAttributes.cy "19"
                , SvgAttributes.r "1"
                ]
                []
            ]

        Heart ->
            [ path
                [ SvgAttributes.d "M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"
                ]
                []
            ]

        HelpCircle ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"
                ]
                []
            , path
                [ SvgAttributes.d "M12 17h.01"
                ]
                []
            ]

        Home ->
            [ path
                [ SvgAttributes.d "M15 21v-8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v8"
                ]
                []
            , path
                [ SvgAttributes.d "M3 10a2 2 0 0 1 .709-1.528l7-5.999a2 2 0 0 1 2.582 0l7 5.999A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"
                ]
                []
            ]

        Image ->
            [ rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            , circle
                [ SvgAttributes.cx "9"
                , SvgAttributes.cy "9"
                , SvgAttributes.r "2"
                ]
                []
            , path
                [ SvgAttributes.d "m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"
                ]
                []
            ]

        Inbox ->
            [ polyline
                [ SvgAttributes.points "22 12 16 12 14 15 10 15 8 12 2 12"
                ]
                []
            , path
                [ SvgAttributes.d "M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z"
                ]
                []
            ]

        Info ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M12 16v-4"
                ]
                []
            , path
                [ SvgAttributes.d "M12 8h.01"
                ]
                []
            ]

        Italic ->
            [ line
                [ SvgAttributes.x1 "19"
                , SvgAttributes.x2 "10"
                , SvgAttributes.y1 "4"
                , SvgAttributes.y2 "4"
                ]
                []
            , line
                [ SvgAttributes.x1 "14"
                , SvgAttributes.x2 "5"
                , SvgAttributes.y1 "20"
                , SvgAttributes.y2 "20"
                ]
                []
            , line
                [ SvgAttributes.x1 "15"
                , SvgAttributes.x2 "9"
                , SvgAttributes.y1 "4"
                , SvgAttributes.y2 "20"
                ]
                []
            ]

        Keyboard ->
            [ path
                [ SvgAttributes.d "M10 8h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M12 12h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M14 8h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M16 12h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M18 8h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M6 8h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M7 16h10"
                ]
                []
            , path
                [ SvgAttributes.d "M8 12h.01"
                ]
                []
            , rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "16"
                , SvgAttributes.x "2"
                , SvgAttributes.y "4"
                , SvgAttributes.rx "2"
                ]
                []
            ]

        Languages ->
            [ path
                [ SvgAttributes.d "m5 8 6 6"
                ]
                []
            , path
                [ SvgAttributes.d "m4 14 6-6 2-3"
                ]
                []
            , path
                [ SvgAttributes.d "M2 5h12"
                ]
                []
            , path
                [ SvgAttributes.d "M7 2h1"
                ]
                []
            , path
                [ SvgAttributes.d "m22 22-5-10-5 10"
                ]
                []
            , path
                [ SvgAttributes.d "M14 18h6"
                ]
                []
            ]

        Layout ->
            [ rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M3 9h18"
                ]
                []
            , path
                [ SvgAttributes.d "M9 21V9"
                ]
                []
            ]

        LayoutDashboard ->
            [ rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "9"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "1"
                ]
                []
            , rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "5"
                , SvgAttributes.x "14"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "1"
                ]
                []
            , rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "9"
                , SvgAttributes.x "14"
                , SvgAttributes.y "12"
                , SvgAttributes.rx "1"
                ]
                []
            , rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "5"
                , SvgAttributes.x "3"
                , SvgAttributes.y "16"
                , SvgAttributes.rx "1"
                ]
                []
            ]

        LayoutGrid ->
            [ rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "7"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "1"
                ]
                []
            , rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "7"
                , SvgAttributes.x "14"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "1"
                ]
                []
            , rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "7"
                , SvgAttributes.x "14"
                , SvgAttributes.y "14"
                , SvgAttributes.rx "1"
                ]
                []
            , rect
                [ SvgAttributes.width "7"
                , SvgAttributes.height "7"
                , SvgAttributes.x "3"
                , SvgAttributes.y "14"
                , SvgAttributes.rx "1"
                ]
                []
            ]

        LifeBuoy ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "m4.93 4.93 4.24 4.24"
                ]
                []
            , path
                [ SvgAttributes.d "m14.83 9.17 4.24-4.24"
                ]
                []
            , path
                [ SvgAttributes.d "m14.83 14.83 4.24 4.24"
                ]
                []
            , path
                [ SvgAttributes.d "m9.17 14.83-4.24 4.24"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "4"
                ]
                []
            ]

        Link ->
            [ path
                [ SvgAttributes.d "M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"
                ]
                []
            , path
                [ SvgAttributes.d "M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"
                ]
                []
            ]

        List ->
            [ path
                [ SvgAttributes.d "M3 12h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M3 18h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M3 6h.01"
                ]
                []
            , path
                [ SvgAttributes.d "M8 12h13"
                ]
                []
            , path
                [ SvgAttributes.d "M8 18h13"
                ]
                []
            , path
                [ SvgAttributes.d "M8 6h13"
                ]
                []
            ]

        Loader ->
            [ path
                [ SvgAttributes.d "M12 2v4"
                ]
                []
            , path
                [ SvgAttributes.d "m16.2 7.8 2.9-2.9"
                ]
                []
            , path
                [ SvgAttributes.d "M18 12h4"
                ]
                []
            , path
                [ SvgAttributes.d "m16.2 16.2 2.9 2.9"
                ]
                []
            , path
                [ SvgAttributes.d "M12 18v4"
                ]
                []
            , path
                [ SvgAttributes.d "m4.9 19.1 2.9-2.9"
                ]
                []
            , path
                [ SvgAttributes.d "M2 12h4"
                ]
                []
            , path
                [ SvgAttributes.d "m4.9 4.9 2.9 2.9"
                ]
                []
            ]

        Loader2 ->
            [ path
                [ SvgAttributes.d "M21 12a9 9 0 1 1-6.219-8.56"
                ]
                []
            ]

        Lock ->
            [ rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "11"
                , SvgAttributes.x "3"
                , SvgAttributes.y "11"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            , path
                [ SvgAttributes.d "M7 11V7a5 5 0 0 1 10 0v4"
                ]
                []
            ]

        LockKeyhole ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "16"
                , SvgAttributes.r "1"
                ]
                []
            , rect
                [ SvgAttributes.x "3"
                , SvgAttributes.y "10"
                , SvgAttributes.width "18"
                , SvgAttributes.height "12"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M7 10V7a5 5 0 0 1 10 0v3"
                ]
                []
            ]

        LogOut ->
            [ path
                [ SvgAttributes.d "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"
                ]
                []
            , polyline
                [ SvgAttributes.points "16 17 21 12 16 7"
                ]
                []
            , line
                [ SvgAttributes.x1 "21"
                , SvgAttributes.x2 "9"
                , SvgAttributes.y1 "12"
                , SvgAttributes.y2 "12"
                ]
                []
            ]

        Mail ->
            [ rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "16"
                , SvgAttributes.x "2"
                , SvgAttributes.y "4"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"
                ]
                []
            ]

        Map ->
            [ path
                [ SvgAttributes.d "M14.106 5.553a2 2 0 0 0 1.788 0l3.659-1.83A1 1 0 0 1 21 4.619v12.764a1 1 0 0 1-.553.894l-4.553 2.277a2 2 0 0 1-1.788 0l-4.212-2.106a2 2 0 0 0-1.788 0l-3.659 1.83A1 1 0 0 1 3 19.381V6.618a1 1 0 0 1 .553-.894l4.553-2.277a2 2 0 0 1 1.788 0z"
                ]
                []
            , path
                [ SvgAttributes.d "M15 5.764v15"
                ]
                []
            , path
                [ SvgAttributes.d "M9 3.236v15"
                ]
                []
            ]

        Maximize ->
            [ path
                [ SvgAttributes.d "M8 3H5a2 2 0 0 0-2 2v3"
                ]
                []
            , path
                [ SvgAttributes.d "M21 8V5a2 2 0 0 0-2-2h-3"
                ]
                []
            , path
                [ SvgAttributes.d "M3 16v3a2 2 0 0 0 2 2h3"
                ]
                []
            , path
                [ SvgAttributes.d "M16 21h3a2 2 0 0 0 2-2v-3"
                ]
                []
            ]

        Menu ->
            [ line
                [ SvgAttributes.x1 "4"
                , SvgAttributes.x2 "20"
                , SvgAttributes.y1 "12"
                , SvgAttributes.y2 "12"
                ]
                []
            , line
                [ SvgAttributes.x1 "4"
                , SvgAttributes.x2 "20"
                , SvgAttributes.y1 "6"
                , SvgAttributes.y2 "6"
                ]
                []
            , line
                [ SvgAttributes.x1 "4"
                , SvgAttributes.x2 "20"
                , SvgAttributes.y1 "18"
                , SvgAttributes.y2 "18"
                ]
                []
            ]

        MessageCircle ->
            [ path
                [ SvgAttributes.d "M7.9 20A9 9 0 1 0 4 16.1L2 22Z"
                ]
                []
            ]

        MessageCircleQuestion ->
            [ path
                [ SvgAttributes.d "M7.9 20A9 9 0 1 0 4 16.1L2 22Z"
                ]
                []
            , path
                [ SvgAttributes.d "M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"
                ]
                []
            , path
                [ SvgAttributes.d "M12 17h.01"
                ]
                []
            ]

        MessageSquare ->
            [ path
                [ SvgAttributes.d "M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"
                ]
                []
            ]

        Mic ->
            [ path
                [ SvgAttributes.d "M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z"
                ]
                []
            , path
                [ SvgAttributes.d "M19 10v2a7 7 0 0 1-14 0v-2"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12"
                , SvgAttributes.y1 "19"
                , SvgAttributes.y2 "22"
                ]
                []
            ]

        Minimize ->
            [ path
                [ SvgAttributes.d "M8 3v3a2 2 0 0 1-2 2H3"
                ]
                []
            , path
                [ SvgAttributes.d "M21 8h-3a2 2 0 0 1-2-2V3"
                ]
                []
            , path
                [ SvgAttributes.d "M3 16h3a2 2 0 0 1 2 2v3"
                ]
                []
            , path
                [ SvgAttributes.d "M16 21v-3a2 2 0 0 1 2-2h3"
                ]
                []
            ]

        Minus ->
            [ path
                [ SvgAttributes.d "M5 12h14"
                ]
                []
            ]

        Monitor ->
            [ rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "14"
                , SvgAttributes.x "2"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                ]
                []
            , line
                [ SvgAttributes.x1 "8"
                , SvgAttributes.x2 "16"
                , SvgAttributes.y1 "21"
                , SvgAttributes.y2 "21"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12"
                , SvgAttributes.y1 "17"
                , SvgAttributes.y2 "21"
                ]
                []
            ]

        Moon ->
            [ path
                [ SvgAttributes.d "M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"
                ]
                []
            ]

        MoreHorizontal ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "19"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "5"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "1"
                ]
                []
            ]

        MoreVertical ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "5"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "19"
                , SvgAttributes.r "1"
                ]
                []
            ]

        OctagonX ->
            [ path
                [ SvgAttributes.d "m15 9-6 6"
                ]
                []
            , path
                [ SvgAttributes.d "M2.586 16.726A2 2 0 0 1 2 15.312V8.688a2 2 0 0 1 .586-1.414l4.688-4.688A2 2 0 0 1 8.688 2h6.624a2 2 0 0 1 1.414.586l4.688 4.688A2 2 0 0 1 22 8.688v6.624a2 2 0 0 1-.586 1.414l-4.688 4.688a2 2 0 0 1-1.414.586H8.688a2 2 0 0 1-1.414-.586z"
                ]
                []
            , path
                [ SvgAttributes.d "m9 9 6 6"
                ]
                []
            ]

        Paintbrush ->
            [ path
                [ SvgAttributes.d "m14.622 17.897-10.68-2.913"
                ]
                []
            , path
                [ SvgAttributes.d "M18.376 2.622a1 1 0 1 1 3.002 3.002L17.36 9.643a.5.5 0 0 0 0 .707l.944.944a2.41 2.41 0 0 1 0 3.408l-.944.944a.5.5 0 0 1-.707 0L8.354 7.348a.5.5 0 0 1 0-.707l.944-.944a2.41 2.41 0 0 1 3.408 0l.944.944a.5.5 0 0 0 .707 0z"
                ]
                []
            , path
                [ SvgAttributes.d "M9 8c-1.804 2.71-3.97 3.46-6.583 3.948a.507.507 0 0 0-.302.819l7.32 8.883a1 1 0 0 0 1.185.204C12.735 20.405 16 16.792 16 15"
                ]
                []
            ]

        Palette ->
            [ circle
                [ SvgAttributes.cx "13.5"
                , SvgAttributes.cy "6.5"
                , SvgAttributes.r ".5"
                , SvgAttributes.fill "currentColor"
                ]
                []
            , circle
                [ SvgAttributes.cx "17.5"
                , SvgAttributes.cy "10.5"
                , SvgAttributes.r ".5"
                , SvgAttributes.fill "currentColor"
                ]
                []
            , circle
                [ SvgAttributes.cx "8.5"
                , SvgAttributes.cy "7.5"
                , SvgAttributes.r ".5"
                , SvgAttributes.fill "currentColor"
                ]
                []
            , circle
                [ SvgAttributes.cx "6.5"
                , SvgAttributes.cy "12.5"
                , SvgAttributes.r ".5"
                , SvgAttributes.fill "currentColor"
                ]
                []
            , path
                [ SvgAttributes.d "M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10c.926 0 1.648-.746 1.648-1.688 0-.437-.18-.835-.437-1.125-.29-.289-.438-.652-.438-1.125a1.64 1.64 0 0 1 1.668-1.668h1.996c3.051 0 5.555-2.503 5.555-5.554C21.965 6.012 17.461 2 12 2z"
                ]
                []
            ]

        PanelLeft ->
            [ rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M9 3v18"
                ]
                []
            ]

        Paperclip ->
            [ path
                [ SvgAttributes.d "M13.234 20.252 21 12.3"
                ]
                []
            , path
                [ SvgAttributes.d "m16 6-8.414 8.586a2 2 0 0 0 0 2.828 2 2 0 0 0 2.828 0l8.414-8.586a4 4 0 0 0 0-5.656 4 4 0 0 0-5.656 0l-8.415 8.585a6 6 0 1 0 8.486 8.486"
                ]
                []
            ]

        Pencil ->
            [ path
                [ SvgAttributes.d "M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z"
                ]
                []
            , path
                [ SvgAttributes.d "m15 5 4 4"
                ]
                []
            ]

        PieChart ->
            [ path
                [ SvgAttributes.d "M21 12c.552 0 1.005-.449.95-.998a10 10 0 0 0-8.953-8.951c-.55-.055-.998.398-.998.95v8a1 1 0 0 0 1 1z"
                ]
                []
            , path
                [ SvgAttributes.d "M21.21 15.89A10 10 0 1 1 8 2.83"
                ]
                []
            ]

        Plus ->
            [ path
                [ SvgAttributes.d "M5 12h14"
                ]
                []
            , path
                [ SvgAttributes.d "M12 5v14"
                ]
                []
            ]

        PlusCircle ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M8 12h8"
                ]
                []
            , path
                [ SvgAttributes.d "M12 8v8"
                ]
                []
            ]

        Presentation ->
            [ path
                [ SvgAttributes.d "M2 3h20"
                ]
                []
            , path
                [ SvgAttributes.d "M21 3v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V3"
                ]
                []
            , path
                [ SvgAttributes.d "m7 21 5-5 5 5"
                ]
                []
            ]

        Radio ->
            [ path
                [ SvgAttributes.d "M4.9 19.1C1 15.2 1 8.8 4.9 4.9"
                ]
                []
            , path
                [ SvgAttributes.d "M7.8 16.2c-2.3-2.3-2.3-6.1 0-8.5"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "2"
                ]
                []
            , path
                [ SvgAttributes.d "M16.2 7.8c2.3 2.3 2.3 6.1 0 8.5"
                ]
                []
            , path
                [ SvgAttributes.d "M19.1 4.9C23 8.8 23 15.1 19.1 19"
                ]
                []
            ]

        RefreshCcw ->
            [ path
                [ SvgAttributes.d "M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"
                ]
                []
            , path
                [ SvgAttributes.d "M3 3v5h5"
                ]
                []
            , path
                [ SvgAttributes.d "M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16"
                ]
                []
            , path
                [ SvgAttributes.d "M16 16h5v5"
                ]
                []
            ]

        RefreshCw ->
            [ path
                [ SvgAttributes.d "M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8"
                ]
                []
            , path
                [ SvgAttributes.d "M21 3v5h-5"
                ]
                []
            , path
                [ SvgAttributes.d "M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16"
                ]
                []
            , path
                [ SvgAttributes.d "M8 16H3v5"
                ]
                []
            ]

        Repeat ->
            [ path
                [ SvgAttributes.d "m17 2 4 4-4 4"
                ]
                []
            , path
                [ SvgAttributes.d "M3 11v-1a4 4 0 0 1 4-4h14"
                ]
                []
            , path
                [ SvgAttributes.d "m7 22-4-4 4-4"
                ]
                []
            , path
                [ SvgAttributes.d "M21 13v1a4 4 0 0 1-4 4H3"
                ]
                []
            ]

        RotateCw ->
            [ path
                [ SvgAttributes.d "M21 12a9 9 0 1 1-9-9c2.52 0 4.93 1 6.74 2.74L21 8"
                ]
                []
            , path
                [ SvgAttributes.d "M21 3v5h-5"
                ]
                []
            ]

        Save ->
            [ path
                [ SvgAttributes.d "M15.2 3a2 2 0 0 1 1.4.6l3.8 3.8a2 2 0 0 1 .6 1.4V19a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z"
                ]
                []
            , path
                [ SvgAttributes.d "M17 21v-7a1 1 0 0 0-1-1H8a1 1 0 0 0-1 1v7"
                ]
                []
            , path
                [ SvgAttributes.d "M7 3v4a1 1 0 0 0 1 1h7"
                ]
                []
            ]

        Scissors ->
            [ circle
                [ SvgAttributes.cx "6"
                , SvgAttributes.cy "6"
                , SvgAttributes.r "3"
                ]
                []
            , path
                [ SvgAttributes.d "M8.12 8.12 12 12"
                ]
                []
            , path
                [ SvgAttributes.d "M20 4 8.12 15.88"
                ]
                []
            , circle
                [ SvgAttributes.cx "6"
                , SvgAttributes.cy "18"
                , SvgAttributes.r "3"
                ]
                []
            , path
                [ SvgAttributes.d "M14.8 14.8 20 20"
                ]
                []
            ]

        Search ->
            [ circle
                [ SvgAttributes.cx "11"
                , SvgAttributes.cy "11"
                , SvgAttributes.r "8"
                ]
                []
            , path
                [ SvgAttributes.d "m21 21-4.3-4.3"
                ]
                []
            ]

        Send ->
            [ path
                [ SvgAttributes.d "M14.536 21.686a.5.5 0 0 0 .937-.024l6.5-19a.496.496 0 0 0-.635-.635l-19 6.5a.5.5 0 0 0-.024.937l7.93 3.18a2 2 0 0 1 1.112 1.11z"
                ]
                []
            , path
                [ SvgAttributes.d "m21.854 2.147-10.94 10.939"
                ]
                []
            ]

        Server ->
            [ rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "8"
                , SvgAttributes.x "2"
                , SvgAttributes.y "2"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            , rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "8"
                , SvgAttributes.x "2"
                , SvgAttributes.y "14"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            , line
                [ SvgAttributes.x1 "6"
                , SvgAttributes.x2 "6.01"
                , SvgAttributes.y1 "6"
                , SvgAttributes.y2 "6"
                ]
                []
            , line
                [ SvgAttributes.x1 "6"
                , SvgAttributes.x2 "6.01"
                , SvgAttributes.y1 "18"
                , SvgAttributes.y2 "18"
                ]
                []
            ]

        Settings ->
            [ path
                [ SvgAttributes.d "M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "3"
                ]
                []
            ]

        Settings2 ->
            [ path
                [ SvgAttributes.d "M20 7h-9"
                ]
                []
            , path
                [ SvgAttributes.d "M14 17H5"
                ]
                []
            , circle
                [ SvgAttributes.cx "17"
                , SvgAttributes.cy "17"
                , SvgAttributes.r "3"
                ]
                []
            , circle
                [ SvgAttributes.cx "7"
                , SvgAttributes.cy "7"
                , SvgAttributes.r "3"
                ]
                []
            ]

        Share ->
            [ path
                [ SvgAttributes.d "M4 12v8a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-8"
                ]
                []
            , polyline
                [ SvgAttributes.points "16 6 12 2 8 6"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "12"
                , SvgAttributes.y1 "2"
                , SvgAttributes.y2 "15"
                ]
                []
            ]

        Shield ->
            [ path
                [ SvgAttributes.d "M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"
                ]
                []
            ]

        ShoppingBag ->
            [ path
                [ SvgAttributes.d "M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"
                ]
                []
            , path
                [ SvgAttributes.d "M3 6h18"
                ]
                []
            , path
                [ SvgAttributes.d "M16 10a4 4 0 0 1-8 0"
                ]
                []
            ]

        ShoppingCart ->
            [ circle
                [ SvgAttributes.cx "8"
                , SvgAttributes.cy "21"
                , SvgAttributes.r "1"
                ]
                []
            , circle
                [ SvgAttributes.cx "19"
                , SvgAttributes.cy "21"
                , SvgAttributes.r "1"
                ]
                []
            , path
                [ SvgAttributes.d "M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"
                ]
                []
            ]

        Smile ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , path
                [ SvgAttributes.d "M8 14s1.5 2 4 2 4-2 4-2"
                ]
                []
            , line
                [ SvgAttributes.x1 "9"
                , SvgAttributes.x2 "9.01"
                , SvgAttributes.y1 "9"
                , SvgAttributes.y2 "9"
                ]
                []
            , line
                [ SvgAttributes.x1 "15"
                , SvgAttributes.x2 "15.01"
                , SvgAttributes.y1 "9"
                , SvgAttributes.y2 "9"
                ]
                []
            ]

        Sparkles ->
            [ path
                [ SvgAttributes.d "M9.937 15.5A2 2 0 0 0 8.5 14.063l-6.135-1.582a.5.5 0 0 1 0-.962L8.5 9.936A2 2 0 0 0 9.937 8.5l1.582-6.135a.5.5 0 0 1 .963 0L14.063 8.5A2 2 0 0 0 15.5 9.937l6.135 1.581a.5.5 0 0 1 0 .964L15.5 14.063a2 2 0 0 0-1.437 1.437l-1.582 6.135a.5.5 0 0 1-.963 0z"
                ]
                []
            , path
                [ SvgAttributes.d "M20 3v4"
                ]
                []
            , path
                [ SvgAttributes.d "M22 5h-4"
                ]
                []
            , path
                [ SvgAttributes.d "M4 17v2"
                ]
                []
            , path
                [ SvgAttributes.d "M5 18H3"
                ]
                []
            ]

        Square ->
            [ rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                ]
                []
            ]

        Star ->
            [ path
                [ SvgAttributes.d "M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z"
                ]
                []
            ]

        StarOff ->
            [ path
                [ SvgAttributes.d "M8.34 8.34 2 9.27l5 4.87L5.82 21 12 17.77 18.18 21l-.59-3.43"
                ]
                []
            , path
                [ SvgAttributes.d "M18.42 12.76 22 9.27l-6.91-1L12 2l-1.44 2.91"
                ]
                []
            , line
                [ SvgAttributes.x1 "2"
                , SvgAttributes.x2 "22"
                , SvgAttributes.y1 "2"
                , SvgAttributes.y2 "22"
                ]
                []
            ]

        StopCircle ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , rect
                [ SvgAttributes.x "9"
                , SvgAttributes.y "9"
                , SvgAttributes.width "6"
                , SvgAttributes.height "6"
                , SvgAttributes.rx "1"
                ]
                []
            ]

        Sun ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "4"
                ]
                []
            , path
                [ SvgAttributes.d "M12 2v2"
                ]
                []
            , path
                [ SvgAttributes.d "M12 20v2"
                ]
                []
            , path
                [ SvgAttributes.d "m4.93 4.93 1.41 1.41"
                ]
                []
            , path
                [ SvgAttributes.d "m17.66 17.66 1.41 1.41"
                ]
                []
            , path
                [ SvgAttributes.d "M2 12h2"
                ]
                []
            , path
                [ SvgAttributes.d "M20 12h2"
                ]
                []
            , path
                [ SvgAttributes.d "m6.34 17.66-1.41 1.41"
                ]
                []
            , path
                [ SvgAttributes.d "m19.07 4.93-1.41 1.41"
                ]
                []
            ]

        Table ->
            [ path
                [ SvgAttributes.d "M12 3v18"
                ]
                []
            , rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                ]
                []
            , path
                [ SvgAttributes.d "M3 9h18"
                ]
                []
            , path
                [ SvgAttributes.d "M3 15h18"
                ]
                []
            ]

        Target ->
            [ circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "10"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "6"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "12"
                , SvgAttributes.r "2"
                ]
                []
            ]

        Terminal ->
            [ polyline
                [ SvgAttributes.points "4 17 10 11 4 5"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "20"
                , SvgAttributes.y1 "19"
                , SvgAttributes.y2 "19"
                ]
                []
            ]

        TerminalSquare ->
            [ path
                [ SvgAttributes.d "m7 11 2-2-2-2"
                ]
                []
            , path
                [ SvgAttributes.d "M11 13h4"
                ]
                []
            , rect
                [ SvgAttributes.width "18"
                , SvgAttributes.height "18"
                , SvgAttributes.x "3"
                , SvgAttributes.y "3"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            ]

        Thermometer ->
            [ path
                [ SvgAttributes.d "M14 4v10.54a4 4 0 1 1-4 0V4a2 2 0 0 1 4 0Z"
                ]
                []
            ]

        ThumbsDown ->
            [ path
                [ SvgAttributes.d "M17 14V2"
                ]
                []
            , path
                [ SvgAttributes.d "M9 18.12 10 14H4.17a2 2 0 0 1-1.92-2.56l2.33-8A2 2 0 0 1 6.5 2H20a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-2.76a2 2 0 0 0-1.79 1.11L12 22a3.13 3.13 0 0 1-3-3.88Z"
                ]
                []
            ]

        ThumbsUp ->
            [ path
                [ SvgAttributes.d "M7 10v12"
                ]
                []
            , path
                [ SvgAttributes.d "M15 5.88 14 10h5.83a2 2 0 0 1 1.92 2.56l-2.33 8A2 2 0 0 1 17.5 22H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.76a2 2 0 0 0 1.79-1.11L12 2a3.13 3.13 0 0 1 3 3.88Z"
                ]
                []
            ]

        Timer ->
            [ line
                [ SvgAttributes.x1 "10"
                , SvgAttributes.x2 "14"
                , SvgAttributes.y1 "2"
                , SvgAttributes.y2 "2"
                ]
                []
            , line
                [ SvgAttributes.x1 "12"
                , SvgAttributes.x2 "15"
                , SvgAttributes.y1 "14"
                , SvgAttributes.y2 "11"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "14"
                , SvgAttributes.r "8"
                ]
                []
            ]

        Trash ->
            [ path
                [ SvgAttributes.d "M3 6h18"
                ]
                []
            , path
                [ SvgAttributes.d "M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"
                ]
                []
            , path
                [ SvgAttributes.d "M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"
                ]
                []
            ]

        Trash2 ->
            [ path
                [ SvgAttributes.d "M3 6h18"
                ]
                []
            , path
                [ SvgAttributes.d "M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"
                ]
                []
            , path
                [ SvgAttributes.d "M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"
                ]
                []
            , line
                [ SvgAttributes.x1 "10"
                , SvgAttributes.x2 "10"
                , SvgAttributes.y1 "11"
                , SvgAttributes.y2 "17"
                ]
                []
            , line
                [ SvgAttributes.x1 "14"
                , SvgAttributes.x2 "14"
                , SvgAttributes.y1 "11"
                , SvgAttributes.y2 "17"
                ]
                []
            ]

        TrendingDown ->
            [ polyline
                [ SvgAttributes.points "22 17 13.5 8.5 8.5 13.5 2 7"
                ]
                []
            , polyline
                [ SvgAttributes.points "16 17 22 17 22 11"
                ]
                []
            ]

        TrendingUp ->
            [ polyline
                [ SvgAttributes.points "22 7 13.5 15.5 8.5 10.5 2 17"
                ]
                []
            , polyline
                [ SvgAttributes.points "16 7 22 7 22 13"
                ]
                []
            ]

        TriangleAlert ->
            [ path
                [ SvgAttributes.d "m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3"
                ]
                []
            , path
                [ SvgAttributes.d "M12 9v4"
                ]
                []
            , path
                [ SvgAttributes.d "M12 17h.01"
                ]
                []
            ]

        Tv ->
            [ rect
                [ SvgAttributes.width "20"
                , SvgAttributes.height "15"
                , SvgAttributes.x "2"
                , SvgAttributes.y "7"
                , SvgAttributes.rx "2"
                , SvgAttributes.ry "2"
                ]
                []
            , polyline
                [ SvgAttributes.points "17 2 12 7 7 2"
                ]
                []
            ]

        Underline ->
            [ path
                [ SvgAttributes.d "M6 4v6a6 6 0 0 0 12 0V4"
                ]
                []
            , line
                [ SvgAttributes.x1 "4"
                , SvgAttributes.x2 "20"
                , SvgAttributes.y1 "20"
                , SvgAttributes.y2 "20"
                ]
                []
            ]

        UploadCloud ->
            [ path
                [ SvgAttributes.d "M12 13v8"
                ]
                []
            , path
                [ SvgAttributes.d "M4 14.899A7 7 0 1 1 15.71 8h1.79a4.5 4.5 0 0 1 2.5 8.242"
                ]
                []
            , path
                [ SvgAttributes.d "m8 17 4-4 4 4"
                ]
                []
            ]

        User ->
            [ path
                [ SvgAttributes.d "M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"
                ]
                []
            , circle
                [ SvgAttributes.cx "12"
                , SvgAttributes.cy "7"
                , SvgAttributes.r "4"
                ]
                []
            ]

        UserRoundX ->
            [ path
                [ SvgAttributes.d "M2 21a8 8 0 0 1 11.873-7"
                ]
                []
            , circle
                [ SvgAttributes.cx "10"
                , SvgAttributes.cy "8"
                , SvgAttributes.r "5"
                ]
                []
            , path
                [ SvgAttributes.d "m17 17 5 5"
                ]
                []
            , path
                [ SvgAttributes.d "m22 17-5 5"
                ]
                []
            ]

        Users ->
            [ path
                [ SvgAttributes.d "M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"
                ]
                []
            , circle
                [ SvgAttributes.cx "9"
                , SvgAttributes.cy "7"
                , SvgAttributes.r "4"
                ]
                []
            , path
                [ SvgAttributes.d "M22 21v-2a4 4 0 0 0-3-3.87"
                ]
                []
            , path
                [ SvgAttributes.d "M16 3.13a4 4 0 0 1 0 7.75"
                ]
                []
            ]

        Video ->
            [ path
                [ SvgAttributes.d "m16 13 5.223 3.482a.5.5 0 0 0 .777-.416V7.87a.5.5 0 0 0-.752-.432L16 10.5"
                ]
                []
            , rect
                [ SvgAttributes.x "2"
                , SvgAttributes.y "6"
                , SvgAttributes.width "14"
                , SvgAttributes.height "12"
                , SvgAttributes.rx "2"
                ]
                []
            ]

        Volume2 ->
            [ path
                [ SvgAttributes.d "M11 4.702a.705.705 0 0 0-1.203-.498L6.413 7.587A1.4 1.4 0 0 1 5.416 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.416a1.4 1.4 0 0 1 .997.413l3.383 3.384A.705.705 0 0 0 11 19.298z"
                ]
                []
            , path
                [ SvgAttributes.d "M16 9a5 5 0 0 1 0 6"
                ]
                []
            , path
                [ SvgAttributes.d "M19.364 18.364a9 9 0 0 0 0-12.728"
                ]
                []
            ]

        VolumeOff ->
            [ path
                [ SvgAttributes.d "M16 9a5 5 0 0 1 .95 2.293"
                ]
                []
            , path
                [ SvgAttributes.d "M19.364 5.636a9 9 0 0 1 1.889 9.96"
                ]
                []
            , path
                [ SvgAttributes.d "m2 2 20 20"
                ]
                []
            , path
                [ SvgAttributes.d "m7 7-.587.587A1.4 1.4 0 0 1 5.416 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.416a1.4 1.4 0 0 1 .997.413l3.383 3.384A.705.705 0 0 0 11 19.298V11"
                ]
                []
            , path
                [ SvgAttributes.d "M9.828 4.172A.686.686 0 0 1 11 4.657v.686"
                ]
                []
            ]

        VolumeX ->
            [ path
                [ SvgAttributes.d "M11 4.702a.705.705 0 0 0-1.203-.498L6.413 7.587A1.4 1.4 0 0 1 5.416 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.416a1.4 1.4 0 0 1 .997.413l3.383 3.384A.705.705 0 0 0 11 19.298z"
                ]
                []
            , line
                [ SvgAttributes.x1 "22"
                , SvgAttributes.x2 "16"
                , SvgAttributes.y1 "9"
                , SvgAttributes.y2 "15"
                ]
                []
            , line
                [ SvgAttributes.x1 "16"
                , SvgAttributes.x2 "22"
                , SvgAttributes.y1 "9"
                , SvgAttributes.y2 "15"
                ]
                []
            ]

        Wallet ->
            [ path
                [ SvgAttributes.d "M19 7V4a1 1 0 0 0-1-1H5a2 2 0 0 0 0 4h15a1 1 0 0 1 1 1v4h-3a2 2 0 0 0 0 4h3a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1"
                ]
                []
            , path
                [ SvgAttributes.d "M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1v-4"
                ]
                []
            ]

        X ->
            [ path
                [ SvgAttributes.d "M18 6 6 18"
                ]
                []
            , path
                [ SvgAttributes.d "m6 6 12 12"
                ]
                []
            ]

        Zap ->
            [ path
                [ SvgAttributes.d "M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z"
                ]
                []
            ]

        ZoomIn ->
            [ circle
                [ SvgAttributes.cx "11"
                , SvgAttributes.cy "11"
                , SvgAttributes.r "8"
                ]
                []
            , line
                [ SvgAttributes.x1 "21"
                , SvgAttributes.x2 "16.65"
                , SvgAttributes.y1 "21"
                , SvgAttributes.y2 "16.65"
                ]
                []
            , line
                [ SvgAttributes.x1 "11"
                , SvgAttributes.x2 "11"
                , SvgAttributes.y1 "8"
                , SvgAttributes.y2 "14"
                ]
                []
            , line
                [ SvgAttributes.x1 "8"
                , SvgAttributes.x2 "14"
                , SvgAttributes.y1 "11"
                , SvgAttributes.y2 "11"
                ]
                []
            ]

        ZoomOut ->
            [ circle
                [ SvgAttributes.cx "11"
                , SvgAttributes.cy "11"
                , SvgAttributes.r "8"
                ]
                []
            , line
                [ SvgAttributes.x1 "21"
                , SvgAttributes.x2 "16.65"
                , SvgAttributes.y1 "21"
                , SvgAttributes.y2 "16.65"
                ]
                []
            , line
                [ SvgAttributes.x1 "8"
                , SvgAttributes.x2 "14"
                , SvgAttributes.y1 "11"
                , SvgAttributes.y2 "11"
                ]
                []
            ]
