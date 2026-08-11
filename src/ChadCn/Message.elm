module ChadCn.Message exposing
    ( Alignment(..), Config, new, withAlignment, withAttributes, view
    , avatar, header, content, footer, group
    )

{-| Provides reusable message layout components.

Ports the shadcn Base UI message at commit `4baadbc6517070ae8f8feb2c97037adc2b305544`
using the Nova style.

This presentation set primarily targets human conversation. AI response, reasoning,
source, and tool presentation belongs in dedicated AI components.

@docs Alignment, Config, new, withAlignment, withAttributes, view
@docs avatar, header, content, footer, group

-}

import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class)


{-| Describes a message and its presentation.
-}
type Config msg
    = Config
        { alignment : Alignment
        , attributes : List (Attribute msg)
        , content : List (Html msg)
        }


{-| Describes which side of a conversation contains a message.
-}
type Alignment
    = Start
    | End


{-| Creates a start-aligned message with caller-owned content.
-}
new : List (Html msg) -> Config msg
new messageContent =
    Config
        { alignment = Start
        , attributes = []
        , content = messageContent
        }


{-| Adds native attributes to the message root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets the message alignment.
-}
withAlignment : Alignment -> Config msg -> Config msg
withAlignment alignment (Config configuration) =
    Config { configuration | alignment = alignment }


{-| Renders a configured message.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-slot" "message"
         , attribute "data-align" (alignmentValue configuration.alignment)
         , class "cn-message gap-2 text-sm group/message relative flex w-full min-w-0 data-[align=end]:flex-row-reverse"
         ]
            ++ configuration.attributes
        )
        configuration.content


{-| Renders a group of consecutive messages.
-}
group : List (Attribute msg) -> List (Html msg) -> Html msg
group attributes messages =
    div
        ([ attribute "data-slot" "message-group"
         , class "cn-message-group gap-2 flex min-w-0 flex-col"
         ]
            ++ attributes
        )
        messages


{-| Renders a message avatar slot.
-}
avatar : List (Attribute msg) -> List (Html msg) -> Html msg
avatar attributes avatarContent =
    div
        ([ attribute "data-slot" "message-avatar"
         , class "cn-message-avatar min-w-8 group-has-data-[slot=message-footer]/message:-translate-y-8 flex w-fit shrink-0 items-center justify-center self-end overflow-hidden rounded-full bg-muted"
         ]
            ++ attributes
        )
        avatarContent


{-| Renders the message body column.
-}
content : List (Attribute msg) -> List (Html msg) -> Html msg
content attributes messageContent =
    div
        ([ attribute "data-slot" "message-content"
         , class "cn-message-content gap-2.5 group-data-[align=end]/message:*:data-slot:self-end flex w-full min-w-0 flex-col wrap-break-word"
         ]
            ++ attributes
        )
        messageContent


{-| Renders content above a message surface.
-}
header : List (Attribute msg) -> List (Html msg) -> Html msg
header attributes headerContent =
    div
        ([ attribute "data-slot" "message-header"
         , class "cn-message-header px-3 text-xs font-medium text-muted-foreground group-has-data-[variant=ghost]/message:px-0 flex max-w-full min-w-0 items-center"
         ]
            ++ attributes
        )
        headerContent


{-| Renders metadata and actions below a message surface.
-}
footer : List (Attribute msg) -> List (Html msg) -> Html msg
footer attributes footerContent =
    div
        ([ attribute "data-slot" "message-footer"
         , class "cn-message-footer px-3 text-xs font-medium text-muted-foreground group-has-data-[variant=ghost]/message:px-0 flex max-w-full min-w-0 items-center group-data-[align=end]/message:justify-end"
         ]
            ++ attributes
        )
        footerContent


{-| Returns the HTML data value for a message alignment.
-}
alignmentValue : Alignment -> String
alignmentValue alignment =
    case alignment of
        Start ->
            "start"

        End ->
            "end"
