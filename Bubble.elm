module ChadCn.Bubble exposing
    ( Alignment(..)
    , Config
    , ReactionSide(..)
    , ReactionsConfig
    , Variant(..)
    , content
    , contentAs
    , group
    , new
    , newReactions
    , view
    , viewReactions
    , withAlignment
    , withAttributes
    , withReactionAlignment
    , withReactionAttributes
    , withReactionSide
    , withVariant
    )

{-| Provides reusable conversation bubble components intended for extraction into a standalone package.

Ports the shadcn Base UI bubble at commit `4baadbc6517070ae8f8feb2c97037adc2b305544`
using the Nova style.

This presentation set primarily targets human conversation. AI response, reasoning,
source, and tool presentation belongs in dedicated AI components.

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
         , class "cn-bubble group/bubble relative flex w-fit min-w-0 flex-col"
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
         , class "cn-bubble-group flex min-w-0 flex-col"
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
         , class "cn-bubble-content w-fit max-w-full min-w-0 overflow-hidden wrap-break-word [button]:text-left [button,a]:transition-colors"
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
         , class "cn-bubble-reactions absolute z-10 flex w-fit items-center justify-center"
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
            "cn-bubble-variant-default"

        Secondary ->
            "cn-bubble-variant-secondary"

        Muted ->
            "cn-bubble-variant-muted"

        Tinted ->
            "cn-bubble-variant-tinted"

        Outline ->
            "cn-bubble-variant-outline"

        Ghost ->
            "cn-bubble-variant-ghost"

        Destructive ->
            "cn-bubble-variant-destructive"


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
            "cn-bubble-reactions-side-top"

        Bottom ->
            "cn-bubble-reactions-side-bottom"


{-| Returns the class for a reaction alignment.
-}
reactionAlignmentClass : Alignment -> String
reactionAlignmentClass alignment =
    case alignment of
        Start ->
            "cn-bubble-reactions-align-start"

        End ->
            "cn-bubble-reactions-align-end"
