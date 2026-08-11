module ChadCn.Bubble exposing
    ( Alignment(..), Config, ReactionSide(..), ReactionsConfig, Variant(..), new
    , withAlignment, withAttributes, withVariant, view, content, contentAs, group
    , newReactions, withReactionAlignment, withReactionAttributes
    , withReactionSide, viewReactions
    )

{-| Provides reusable conversation bubble components.

Ports the shadcn Base UI bubble at commit `4baadbc6517070ae8f8feb2c97037adc2b305544`
using the Nova style.

This presentation set primarily targets human conversation. AI response, reasoning,
source, and tool presentation belongs in dedicated AI components.

@docs Alignment, Config, ReactionSide, ReactionsConfig, Variant, new
@docs withAlignment, withAttributes, withVariant, view, content, contentAs, group
@docs newReactions, withReactionAlignment, withReactionAttributes
@docs withReactionSide, viewReactions

-}

import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class)


{-| Describes a bubble and its presentation.
-}
type Config msg
    = Config
        { alignment : Alignment
        , attributes : List (Attribute msg)
        , content : List (Html msg)
        , variant : Variant
        }


{-| Describes a reaction row and its placement.
-}
type ReactionsConfig msg
    = ReactionsConfig
        { alignment : Alignment
        , attributes : List (Attribute msg)
        , content : List (Html msg)
        , side : ReactionSide
        }


{-| Describes which side contains conversational content.
-}
type Alignment
    = Start
    | End


{-| Describes a bubble's visual emphasis.
-}
type Variant
    = Default
    | Secondary
    | Muted
    | Tinted
    | Outline
    | Ghost
    | Destructive


{-| Describes which edge anchors reactions.
-}
type ReactionSide
    = Top
    | Bottom


{-| Creates a default bubble with caller-owned content.
-}
new : List (Html msg) -> Config msg
new bubbleContent =
    Config
        { alignment = Start
        , attributes = []
        , content = bubbleContent
        , variant = Default
        }


{-| Adds native attributes to the bubble root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the bubble alignment.
-}
withAlignment : Alignment -> Config msg -> Config msg
withAlignment alignment (Config configuration) =
    Config { configuration | alignment = alignment }


{-| Sets the bubble's visual emphasis.
-}
withVariant : Variant -> Config msg -> Config msg
withVariant variant (Config configuration) =
    Config { configuration | variant = variant }


{-| Renders a configured bubble.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-slot" "bubble"
         , attribute "data-variant" (variantValue configuration.variant)
         , attribute "data-align" (alignmentValue configuration.alignment)
         , class "cn-bubble max-w-[80%] gap-1 data-[align=end]:self-end data-[variant=ghost]:max-w-full group-data-[align=end]/message:self-end group/bubble relative flex w-fit min-w-0 flex-col"
         , class (variantClass configuration.variant)
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Renders a group of consecutive bubbles.
-}
group : List (Attribute msg) -> List (Html msg) -> Html msg
group attributes bubbles =
    div
        ([ attribute "data-slot" "bubble-group"
         , class "cn-bubble-group gap-2 flex min-w-0 flex-col"
         ]
            ++ attributes
        )
        bubbles


{-| Renders a bubble's visible surface.
-}
content : List (Attribute msg) -> List (Html msg) -> Html msg
content =
    contentAs div


{-| Renders a bubble surface with a caller-selected element.
-}
contentAs :
    (List (Attribute msg) -> List (Html msg) -> Html msg)
    -> List (Attribute msg)
    -> List (Html msg)
    -> Html msg
contentAs render attributes bubbleContent =
    render
        ([ attribute "data-slot" "bubble-content"
         , class "cn-bubble-content rounded-xl border border-transparent px-3 py-2 text-sm leading-relaxed group-data-[align=end]/bubble:self-end [button,a]:outline-none [button,a]:focus-visible:border-ring [button,a]:focus-visible:ring-3 [button,a]:focus-visible:ring-ring/50 w-fit max-w-full min-w-0 overflow-hidden wrap-break-word [button]:text-left [button,a]:transition-colors"
         ]
            ++ attributes
        )
        bubbleContent


{-| Creates a reaction row anchored to the bottom end of a bubble.
-}
newReactions : List (Html msg) -> ReactionsConfig msg
newReactions reactionContent =
    ReactionsConfig
        { alignment = End
        , attributes = []
        , content = reactionContent
        , side = Bottom
        }


{-| Adds native attributes to a reaction row.
-}
withReactionAttributes : List (Attribute msg) -> ReactionsConfig msg -> ReactionsConfig msg
withReactionAttributes attributes (ReactionsConfig configuration) =
    ReactionsConfig { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the inline placement of a reaction row.
-}
withReactionAlignment : Alignment -> ReactionsConfig msg -> ReactionsConfig msg
withReactionAlignment alignment (ReactionsConfig configuration) =
    ReactionsConfig { configuration | alignment = alignment }


{-| Sets the edge anchoring a reaction row.
-}
withReactionSide : ReactionSide -> ReactionsConfig msg -> ReactionsConfig msg
withReactionSide side (ReactionsConfig configuration) =
    ReactionsConfig { configuration | side = side }


{-| Renders a configured reaction row.
-}
viewReactions : ReactionsConfig msg -> Html msg
viewReactions (ReactionsConfig configuration) =
    div
        ([ attribute "data-slot" "bubble-reactions"
         , attribute "data-align" (alignmentValue configuration.alignment)
         , attribute "data-side" (reactionSideValue configuration.side)
         , class "cn-bubble-reactions shrink-0 gap-1 rounded-full bg-muted px-1.5 py-0.5 text-sm ring-3 ring-card has-[button]:p-0 absolute z-10 flex w-fit items-center justify-center"
         , class (reactionSideClass configuration.side)
         , class (reactionAlignmentClass configuration.alignment)
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Returns the HTML data value for an alignment.
-}
alignmentValue : Alignment -> String
alignmentValue alignment =
    case alignment of
        Start ->
            "start"

        End ->
            "end"


{-| Returns the HTML data value for a bubble variant.
-}
variantValue : Variant -> String
variantValue variant =
    case variant of
        Default ->
            "default"

        Secondary ->
            "secondary"

        Muted ->
            "muted"

        Tinted ->
            "tinted"

        Outline ->
            "outline"

        Ghost ->
            "ghost"

        Destructive ->
            "destructive"


{-| Returns the class for a bubble variant.
-}
variantClass : Variant -> String
variantClass variant =
    case variant of
        Default ->
            "cn-bubble-variant-default *:data-[slot=bubble-content]:bg-primary *:data-[slot=bubble-content]:text-primary-foreground [&>[data-slot=bubble-content]:is(button,a):hover]:bg-primary/80"

        Secondary ->
            "cn-bubble-variant-secondary *:data-[slot=bubble-content]:bg-secondary *:data-[slot=bubble-content]:text-secondary-foreground [&>[data-slot=bubble-content]:is(button,a):hover]:bg-[color-mix(in_oklch,var(--secondary),var(--foreground)_5%)]"

        Muted ->
            "cn-bubble-variant-muted *:data-[slot=bubble-content]:bg-muted [&>[data-slot=bubble-content]:is(button,a):hover]:bg-[color-mix(in_oklch,var(--muted),var(--foreground)_5%)]"

        Tinted ->
            "cn-bubble-variant-tinted *:data-[slot=bubble-content]:bg-[oklch(from_var(--primary)_0.93_calc(c*0.4)_h)] *:data-[slot=bubble-content]:text-foreground dark:*:data-[slot=bubble-content]:bg-[oklch(from_var(--primary)_0.3_calc(c*0.4)_h)] [&>[data-slot=bubble-content]:is(button,a):hover]:bg-[oklch(from_var(--primary)_0.88_calc(c*0.5)_h)] dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-[oklch(from_var(--primary)_0.35_calc(c*0.5)_h)]"

        Outline ->
            "cn-bubble-variant-outline *:data-[slot=bubble-content]:border-border *:data-[slot=bubble-content]:bg-background [&>[data-slot=bubble-content]:is(button,a):hover]:bg-muted [&>[data-slot=bubble-content]:is(button,a):hover]:text-foreground dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-input/30"

        Ghost ->
            "cn-bubble-variant-ghost border-none *:data-[slot=bubble-content]:rounded-none *:data-[slot=bubble-content]:bg-transparent *:data-[slot=bubble-content]:p-0 [&>[data-slot=bubble-content]:is(button,a):hover]:bg-muted [&>[data-slot=bubble-content]:is(button,a):hover]:text-foreground dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-muted/50"

        Destructive ->
            "cn-bubble-variant-destructive *:data-[slot=bubble-content]:bg-destructive/10 *:data-[slot=bubble-content]:text-destructive dark:*:data-[slot=bubble-content]:bg-destructive/20 [&>[data-slot=bubble-content]:is(button,a):hover]:bg-destructive/20 dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-destructive/30"


{-| Returns the HTML data value for a reaction edge.
-}
reactionSideValue : ReactionSide -> String
reactionSideValue side =
    case side of
        Top ->
            "top"

        Bottom ->
            "bottom"


{-| Returns the class for a reaction edge.
-}
reactionSideClass : ReactionSide -> String
reactionSideClass side =
    case side of
        Top ->
            "cn-bubble-reactions-side-top top-0 -translate-y-3/4"

        Bottom ->
            "cn-bubble-reactions-side-bottom bottom-0 translate-y-3/4"


{-| Returns the class for a reaction alignment.
-}
reactionAlignmentClass : Alignment -> String
reactionAlignmentClass alignment =
    case alignment of
        Start ->
            "cn-bubble-reactions-align-start left-3"

        End ->
            "cn-bubble-reactions-align-end right-3"
