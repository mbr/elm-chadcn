module ChadCn.Attachment exposing
    ( Config, Orientation(..), Size(..), State(..), new
    , withAttributes, withOrientation, withSize, withState, view
    , title, description, content, media, imageMedia, action, actionUsing, actions
    , group, trigger, triggerAs
    )

{-| Provides reusable attachment components.

Ports the shadcn Base UI attachment at commit `4baadbc6517070ae8f8feb2c97037adc2b305544`
using the Nova style.

This presentation set primarily targets human conversation. AI response, reasoning,
source, and tool presentation belongs in dedicated AI components.

@docs Config, Orientation, Size, State, new
@docs withAttributes, withOrientation, withSize, withState, view
@docs title, description, content, media, imageMedia, action, actionUsing, actions
@docs group, trigger, triggerAs

-}

import ChadCn.Button as Button
import Html exposing (Attribute, Html, button, div, span)
import Html.Attributes exposing (attribute, class, style, type_)


{-| Describes an attachment and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , orientation : Orientation
        , size : Size
        , state : State
        }


{-| Describes an attachment's lifecycle presentation.
-}
type State
    = Idle
    | Uploading
    | Processing
    | Error
    | Done


{-| Describes an attachment's spatial arrangement.
-}
type Orientation
    = Horizontal
    | Vertical


{-| Describes an attachment's density.
-}
type Size
    = Default
    | Small
    | ExtraSmall


{-| Creates a completed horizontal attachment with caller-owned content.
-}
new : List (Html msg) -> Config msg
new attachmentContent =
    Config
        { attributes = []
        , content = attachmentContent
        , orientation = Horizontal
        , size = Default
        , state = Done
        }


{-| Adds native attributes to the attachment root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the attachment lifecycle presentation.
-}
withState : State -> Config msg -> Config msg
withState state (Config configuration) =
    Config { configuration | state = state }


{-| Sets the attachment's spatial arrangement.
-}
withOrientation : Orientation -> Config msg -> Config msg
withOrientation orientation (Config configuration) =
    Config { configuration | orientation = orientation }


{-| Sets the attachment density.
-}
withSize : Size -> Config msg -> Config msg
withSize size (Config configuration) =
    Config { configuration | size = size }


{-| Renders a configured attachment.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-slot" "attachment"
         , attribute "data-state" (stateValue configuration.state)
         , attribute "data-size" (sizeValue configuration.size)
         , attribute "data-orientation" (orientationValue configuration.orientation)
         , class "cn-attachment w-fit rounded-xl focus-within:ring-1 focus-within:ring-ring/50 group/attachment relative flex max-w-full min-w-0 shrink-0 flex-wrap border bg-card text-card-foreground transition-colors has-[>a,>button]:hover:bg-muted/50 data-[state=error]:border-destructive/30 data-[state=idle]:border-dashed"
         , class (sizeClass configuration.size)
         , class (orientationClass configuration.orientation)
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Renders an icon attachment preview.
-}
media : List (Attribute msg) -> List (Html msg) -> Html msg
media =
    viewMedia "icon" "cn-attachment-media-variant-icon"


{-| Renders an image attachment preview.
-}
imageMedia : List (Attribute msg) -> List (Html msg) -> Html msg
imageMedia =
    viewMedia "image" "cn-attachment-media-variant-image opacity-60 group-data-[state=idle]/attachment:opacity-100 group-data-[state=done]/attachment:opacity-100 *:[img]:aspect-square *:[img]:w-full *:[img]:object-cover"


{-| Renders attachment media with a configured presentation.
-}
viewMedia : String -> String -> List (Attribute msg) -> List (Html msg) -> Html msg
viewMedia variant variantClass attributes mediaContent =
    div
        ([ attribute "data-slot" "attachment-media"
         , attribute "data-variant" variant
         , class "cn-attachment-media w-10 rounded-lg bg-muted text-foreground group-data-[size=sm]/attachment:w-8 group-data-[size=xs]/attachment:w-7 group-data-[size=xs]/attachment:rounded-md group-data-[orientation=vertical]/attachment:w-full [&_svg:not([class*='size-'])]:size-4 group-data-[size=xs]/attachment:[&_svg:not([class*='size-'])]:size-3.5 group-data-[orientation=vertical]/attachment:[&_svg:not([class*='size-'])]:size-6 group-data-[orientation=vertical]/attachment:*:data-[slot=spinner]:size-6! relative flex aspect-square shrink-0 items-center justify-center overflow-hidden group-data-[state=error]/attachment:bg-destructive/10 group-data-[state=error]/attachment:text-destructive [&_svg]:pointer-events-none"
         , class variantClass
         ]
            ++ attributes
        )
        mediaContent


{-| Renders the attachment metadata column.
-}
content : List (Attribute msg) -> List (Html msg) -> Html msg
content attributes attachmentContent =
    div
        ([ attribute "data-slot" "attachment-content"
         , class "cn-attachment-content leading-tight group-data-[orientation=vertical]/attachment:px-1 max-w-full min-w-0 flex-1"
         ]
            ++ attributes
        )
        attachmentContent


{-| Renders an attachment title.
-}
title : List (Attribute msg) -> List (Html msg) -> Html msg
title attributes titleContent =
    -- TODO: Restore the removed processing shimmer animation without external CSS.
    span
        ([ attribute "data-slot" "attachment-title"
         , class "cn-attachment-title font-medium block max-w-full min-w-0 truncate"
         ]
            ++ attributes
        )
        titleContent


{-| Renders attachment metadata or status text.
-}
description : List (Attribute msg) -> List (Html msg) -> Html msg
description attributes descriptionContent =
    span
        ([ attribute "data-slot" "attachment-description"
         , class "cn-attachment-description mt-0.5 text-xs block max-w-full min-w-0 truncate text-muted-foreground group-data-[state=error]/attachment:text-destructive/80"
         ]
            ++ attributes
        )
        descriptionContent


{-| Renders attachment action controls.
-}
actions : List (Attribute msg) -> List (Html msg) -> Html msg
actions attributes actionContent =
    div
        ([ attribute "data-slot" "attachment-actions"
         , class "cn-attachment-actions relative z-20 group-data-[orientation=vertical]/attachment:absolute group-data-[orientation=vertical]/attachment:top-3 group-data-[orientation=vertical]/attachment:right-3 group-data-[orientation=vertical]/attachment:gap-1 flex shrink-0 items-center"
         ]
            ++ attributes
        )
        actionContent


{-| Renders a default icon action.
-}
action : List (Attribute msg) -> List (Html msg) -> Html msg
action attributes actionContent =
    Button.new actionContent
        |> Button.withVariant Button.Ghost
        |> Button.withSize Button.ExtraSmallIcon
        |> Button.withAttributes attributes
        |> actionUsing


{-| Renders a caller-configured button as an attachment action.
-}
actionUsing : Button.Config msg -> Html msg
actionUsing buttonConfiguration =
    buttonConfiguration
        |> Button.withAttributes
            [ attribute "data-slot" "attachment-action"
            , class "cn-attachment-action"
            ]
        |> Button.view


{-| Renders a full-card button trigger.
-}
trigger : List (Attribute msg) -> List (Html msg) -> Html msg
trigger attributes triggerContent =
    triggerAs button (type_ "button" :: attributes) triggerContent


{-| Renders a full-card trigger with a caller-selected element.
-}
triggerAs :
    (List (Attribute msg) -> List (Html msg) -> Html msg)
    -> List (Attribute msg)
    -> List (Html msg)
    -> Html msg
triggerAs render attributes triggerContent =
    render
        ([ attribute "data-slot" "attachment-trigger"
         , class "cn-attachment-trigger absolute inset-0 z-10 outline-none"
         ]
            ++ attributes
        )
        triggerContent


{-| Renders a horizontally scrollable attachment collection.
-}
group : List (Attribute msg) -> List (Html msg) -> Html msg
group attributes attachments =
    -- TODO: Restore the removed scroll-linked edge fade animation without external CSS.
    div
        ([ attribute "data-slot" "attachment-group"
         , class "cn-attachment-group gap-3 scroll-px-1 py-1 flex min-w-0 snap-x snap-mandatory scrollbar-none overflow-x-auto overscroll-x-contain *:data-[slot=attachment]:flex-none *:data-[slot=attachment]:snap-start"
         , style "--attachment-scroll-fade-mask" "linear-gradient(to right, transparent 0, #000 min(12%, calc(var(--spacing) * 10)), #000 calc(100% - min(12%, calc(var(--spacing) * 10))), transparent 100%)"
         , style "-webkit-mask-image" "var(--attachment-scroll-fade-mask)"
         , style "mask-image" "var(--attachment-scroll-fade-mask)"
         , style "-webkit-mask-composite" "source-in"
         , style "mask-composite" "intersect"
         , style "-webkit-mask-repeat" "no-repeat"
         , style "mask-repeat" "no-repeat"
         ]
            ++ attributes
        )
        attachments


{-| Returns the HTML data value for an attachment state.
-}
stateValue : State -> String
stateValue state =
    case state of
        Idle ->
            "idle"

        Uploading ->
            "uploading"

        Processing ->
            "processing"

        Error ->
            "error"

        Done ->
            "done"


{-| Returns the HTML data value for an attachment size.
-}
sizeValue : Size -> String
sizeValue size =
    case size of
        Default ->
            "default"

        Small ->
            "sm"

        ExtraSmall ->
            "xs"


{-| Returns the class for an attachment size.
-}
sizeClass : Size -> String
sizeClass size =
    case size of
        Default ->
            "cn-attachment-size-default gap-2 text-sm has-data-[slot=attachment-content]:px-2.5 has-data-[slot=attachment-content]:py-2 has-data-[slot=attachment-media]:p-2"

        Small ->
            "cn-attachment-size-sm gap-2.5 text-xs has-data-[slot=attachment-content]:px-2 has-data-[slot=attachment-content]:py-1.5 has-data-[slot=attachment-media]:p-1.5"

        ExtraSmall ->
            "cn-attachment-size-xs gap-1.5 rounded-lg text-xs has-data-[slot=attachment-content]:px-1.5 has-data-[slot=attachment-content]:py-1 has-data-[slot=attachment-media]:p-1"


{-| Returns the HTML data value for an attachment orientation.
-}
orientationValue : Orientation -> String
orientationValue orientation =
    case orientation of
        Horizontal ->
            "horizontal"

        Vertical ->
            "vertical"


{-| Returns the class for an attachment orientation.
-}
orientationClass : Orientation -> String
orientationClass orientation =
    case orientation of
        Horizontal ->
            "cn-attachment-orientation-horizontal min-w-40 items-center"

        Vertical ->
            "cn-attachment-orientation-vertical w-24 has-data-[slot=attachment-content]:w-30 flex-col"
