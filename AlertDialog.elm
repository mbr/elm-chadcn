module ChadCn.AlertDialog exposing
    ( Config
    , Msg
    , Size(..)
    , focusInitial
    , new
    , subscriptions
    , update
    , view
    , withAction
    , withActionAttributes
    , withActionDisabled
    , withActionVariant
    , withCancelAttributes
    , withCancelContent
    , withContent
    , withContentAttributes
    , withDescription
    , withInitialFocusId
    , withMedia
    , withSize
    )

{-| Provides a controlled shadcn Base UI and Nova-style alert dialog intended for extraction into a standalone package.
-}

import Browser.Dom as Dom
import Browser.Events
import ChadCn.Button as Button
import Html exposing (Attribute, Html, div, h2, p, text)
import Html.Attributes exposing (attribute, class, id, tabindex)
import Html.Events
import Json.Decode as Decode
import Task


{-| Describes an alert dialog and its responses.
-}
type Config msg
    = Config
        { action : Maybe (Action msg)
        , cancelAttributes : List (Attribute msg)
        , cancelContent : List (Html msg)
        , content : List (Html msg)
        , contentAttributes : List (Attribute msg)
        , description : Maybe (List (Html msg))
        , id : String
        , initialFocusId : Maybe String
        , media : Maybe (List (Html msg))
        , onCancel : msg
        , size : Size
        , title : List (Html msg)
        , translate : Msg -> msg
        }


{-| Describes the alert dialog's primary response.
-}
type Action msg
    = Action
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , disabled : Bool
        , message : msg
        , variant : Button.Variant
        }


{-| Describes events handled by an alert dialog.
-}
type Msg
    = CancelPressed
    | FinishedFocus
    | FocusedEnd
    | FocusedStart
    | PressedEscape


{-| Controls the alert dialog's constrained width.
-}
type Size
    = Default
    | Small


{-| Creates an alert dialog configuration with an accessible title and cancellation response.
-}
new : String -> (Msg -> msg) -> msg -> List (Html msg) -> Config msg
new dialogId translate onCancel title =
    Config
        { action = Nothing
        , cancelAttributes = []
        , cancelContent = [ text "Cancel" ]
        , content = []
        , contentAttributes = []
        , description = Nothing
        , id = dialogId
        , initialFocusId = Nothing
        , media = Nothing
        , onCancel = onCancel
        , size = Default
        , title = title
        , translate = translate
        }


{-| Sets the primary response and its message.
-}
withAction : msg -> List (Html msg) -> Config msg -> Config msg
withAction message content (Config configuration) =
    Config
        { configuration
            | action =
                Just
                    (Action
                        { attributes = []
                        , content = content
                        , disabled = False
                        , message = message
                        , variant = Button.Default
                        }
                    )
        }


{-| Adds native attributes to the primary response.
-}
withActionAttributes : List (Attribute msg) -> Config msg -> Config msg
withActionAttributes attributes (Config configuration) =
    Config
        { configuration
            | action =
                Maybe.map
                    (\(Action action) ->
                        Action { action | attributes = action.attributes ++ attributes }
                    )
                    configuration.action
        }


{-| Sets whether the primary response accepts interaction.
-}
withActionDisabled : Bool -> Config msg -> Config msg
withActionDisabled disabled (Config configuration) =
    Config
        { configuration
            | action =
                Maybe.map
                    (\(Action action) -> Action { action | disabled = disabled })
                    configuration.action
        }


{-| Sets the primary response's button variant.
-}
withActionVariant : Button.Variant -> Config msg -> Config msg
withActionVariant variant (Config configuration) =
    Config
        { configuration
            | action =
                Maybe.map
                    (\(Action action) -> Action { action | variant = variant })
                    configuration.action
        }


{-| Adds native attributes to the cancellation response.
-}
withCancelAttributes : List (Attribute msg) -> Config msg -> Config msg
withCancelAttributes attributes (Config configuration) =
    Config
        { configuration
            | cancelAttributes = configuration.cancelAttributes ++ attributes
        }


{-| Replaces the cancellation response's content.
-}
withCancelContent : List (Html msg) -> Config msg -> Config msg
withCancelContent content (Config configuration) =
    Config { configuration | cancelContent = content }


{-| Sets additional content between the heading and responses.
-}
withContent : List (Html msg) -> Config msg -> Config msg
withContent content (Config configuration) =
    Config { configuration | content = content }


{-| Adds native attributes to the alert dialog popup.
-}
withContentAttributes : List (Attribute msg) -> Config msg -> Config msg
withContentAttributes attributes (Config configuration) =
    Config
        { configuration
            | contentAttributes = configuration.contentAttributes ++ attributes
        }


{-| Sets supporting alert dialog text.
-}
withDescription : List (Html msg) -> Config msg -> Config msg
withDescription description (Config configuration) =
    Config { configuration | description = Just description }


{-| Sets the element focused when the alert dialog is rendered.
-}
withInitialFocusId : String -> Config msg -> Config msg
withInitialFocusId elementId (Config configuration) =
    Config { configuration | initialFocusId = Just elementId }


{-| Sets media rendered with the alert dialog heading.
-}
withMedia : List (Html msg) -> Config msg -> Config msg
withMedia media (Config configuration) =
    Config { configuration | media = Just media }


{-| Sets the alert dialog's constrained width.
-}
withSize : Size -> Config msg -> Config msg
withSize size (Config configuration) =
    Config { configuration | size = size }


{-| Moves focus to the alert dialog's safe response.
-}
focusInitial : Config msg -> Cmd msg
focusInitial (Config configuration) =
    focus configuration.translate
        (initialFocusTarget configuration configuration.id)


{-| Applies an alert dialog event.
-}
update : Config msg -> Msg -> Cmd msg
update (Config configuration) message =
    case message of
        CancelPressed ->
            schedule configuration.onCancel

        FinishedFocus ->
            Cmd.none

        FocusedEnd ->
            focus configuration.translate
                (initialFocusTarget configuration configuration.id)

        FocusedStart ->
            focus configuration.translate
                (lastFocusTarget configuration configuration.id)

        PressedEscape ->
            schedule configuration.onCancel


{-| Subscribes to keyboard cancellation.
-}
subscriptions : Config msg -> Sub msg
subscriptions (Config configuration) =
    Browser.Events.onKeyDown
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    if key == "Escape" then
                        Decode.succeed (configuration.translate PressedEscape)

                    else
                        Decode.fail "Not an alert dialog dismissal key"
                )
        )


{-| Renders the alert dialog.
-}
view : Config msg -> Html msg
view config =
    div
        [ attribute "data-slot" "alert-dialog"
        , class "contents"
        ]
        [ viewPortal config ]


{-| Renders the alert dialog portal contents.
-}
viewPortal : Config msg -> Html msg
viewPortal ((Config configuration) as config) =
    div
        [ attribute "data-slot" "alert-dialog-portal"
        , class "contents"
        ]
        [ div
            [ attribute "data-slot" "alert-dialog-overlay"
            , class "cn-alert-dialog-overlay bg-black/10 supports-backdrop-filter:backdrop-blur-xs fixed inset-0 isolate z-50"
            ]
            []
        , viewPopup configuration.id config
        ]


{-| Renders the modal alert dialog popup.
-}
viewPopup : String -> Config msg -> Html msg
viewPopup dialogId (Config configuration) =
    div
        ([ id (contentId dialogId)
         , attribute "data-slot" "alert-dialog-content"
         , attribute "data-size" (sizeName configuration.size)
         , attribute "aria-labelledby" (titleId dialogId)
         , attribute "aria-modal" "true"
         , attribute "role" "alertdialog"
         , class "cn-alert-dialog-content bg-popover text-popover-foreground ring-foreground/10 gap-4 rounded-xl p-4 ring-1 data-[size=default]:max-w-xs data-[size=sm]:max-w-xs data-[size=default]:sm:max-w-sm group/alert-dialog-content fixed top-1/2 left-1/2 z-50 grid w-full -translate-x-1/2 -translate-y-1/2 outline-none"
         , tabindex -1
         ]
            ++ descriptionAttributes configuration.description dialogId
            ++ configuration.contentAttributes
        )
        ([ focusSentinel configuration.translate FocusedStart
         , viewHeader dialogId configuration
         ]
            ++ configuration.content
            ++ [ viewFooter dialogId configuration
               , focusSentinel configuration.translate FocusedEnd
               ]
        )


{-| Renders the alert dialog heading.
-}
viewHeader : String -> { config | description : Maybe (List (Html msg)), media : Maybe (List (Html msg)), title : List (Html msg) } -> Html msg
viewHeader dialogId configuration =
    div
        [ attribute "data-slot" "alert-dialog-header"
        , class "cn-alert-dialog-header grid grid-rows-[auto_1fr] place-items-center gap-1.5 text-center has-data-[slot=alert-dialog-media]:grid-rows-[auto_auto_1fr] has-data-[slot=alert-dialog-media]:gap-x-4 sm:group-data-[size=default]/alert-dialog-content:place-items-start sm:group-data-[size=default]/alert-dialog-content:text-left sm:group-data-[size=default]/alert-dialog-content:has-data-[slot=alert-dialog-media]:grid-rows-[auto_1fr]"
        ]
        (viewMedia configuration.media
            ++ [ h2
                    [ id (titleId dialogId)
                    , attribute "data-slot" "alert-dialog-title"
                    , class "cn-alert-dialog-title text-base font-medium sm:group-data-[size=default]/alert-dialog-content:group-has-data-[slot=alert-dialog-media]/alert-dialog-content:col-start-2 cn-font-heading font-heading"
                    ]
                    configuration.title
               ]
            ++ viewDescription dialogId configuration.description
        )


{-| Renders optional alert dialog media.
-}
viewMedia : Maybe (List (Html msg)) -> List (Html msg)
viewMedia media =
    case media of
        Just content ->
            [ div
                [ attribute "data-slot" "alert-dialog-media"
                , class "cn-alert-dialog-media bg-muted mb-2 inline-flex size-10 items-center justify-center rounded-md sm:group-data-[size=default]/alert-dialog-content:row-span-2 *:[svg:not([class*='size-'])]:size-6"
                ]
                content
            ]

        Nothing ->
            []


{-| Renders optional alert dialog supporting text.
-}
viewDescription : String -> Maybe (List (Html msg)) -> List (Html msg)
viewDescription dialogId description =
    case description of
        Just content ->
            [ p
                [ id (descriptionId dialogId)
                , attribute "data-slot" "alert-dialog-description"
                , class "cn-alert-dialog-description text-muted-foreground *:[a]:hover:text-foreground text-sm text-balance md:text-pretty *:[a]:underline *:[a]:underline-offset-3"
                ]
                content
            ]

        Nothing ->
            []


{-| Renders explicit alert dialog responses.
-}
viewFooter : String -> { config | action : Maybe (Action msg), cancelAttributes : List (Attribute msg), cancelContent : List (Html msg), translate : Msg -> msg } -> Html msg
viewFooter dialogId configuration =
    div
        [ attribute "data-slot" "alert-dialog-footer"
        , class "cn-alert-dialog-footer bg-muted/50 -mx-4 -mb-4 rounded-b-xl border-t p-4 flex flex-col-reverse gap-2 group-data-[size=sm]/alert-dialog-content:grid group-data-[size=sm]/alert-dialog-content:grid-cols-2 sm:flex-row sm:justify-end"
        ]
        (viewCancel dialogId configuration
            :: viewAction dialogId configuration.action
        )


{-| Renders the alert dialog cancellation response.
-}
viewCancel : String -> { config | cancelAttributes : List (Attribute msg), cancelContent : List (Html msg), translate : Msg -> msg } -> Html msg
viewCancel dialogId configuration =
    Button.new configuration.cancelContent
        |> Button.withAttributes
            ([ id (cancelButtonId dialogId)
             , attribute "data-slot" "alert-dialog-cancel"
             , class "cn-alert-dialog-cancel"
             ]
                ++ configuration.cancelAttributes
            )
        |> Button.withOnClick (configuration.translate CancelPressed)
        |> Button.withVariant Button.Outline
        |> Button.view


{-| Renders the configured primary response.
-}
viewAction : String -> Maybe (Action msg) -> List (Html msg)
viewAction dialogId action =
    case action of
        Just (Action configuration) ->
            [ Button.new configuration.content
                |> Button.withAttributes
                    ([ id (actionButtonId dialogId)
                     , attribute "data-slot" "alert-dialog-action"
                     , class "cn-alert-dialog-action"
                     ]
                        ++ configuration.attributes
                    )
                |> Button.withDisabled configuration.disabled
                |> Button.withOnClick configuration.message
                |> Button.withVariant configuration.variant
                |> Button.view
            ]

        Nothing ->
            []


{-| Renders an invisible focus-loop boundary.
-}
focusSentinel : (Msg -> msg) -> Msg -> Html msg
focusSentinel translate message =
    Html.span
        [ class "fixed size-px overflow-hidden opacity-0"
        , tabindex 0
        , Html.Events.onFocus (translate message)
        ]
        []


{-| Returns the initial focus target.
-}
initialFocusTarget : { config | initialFocusId : Maybe String } -> String -> String
initialFocusTarget configuration dialogId =
    Maybe.withDefault (cancelButtonId dialogId) configuration.initialFocusId


{-| Returns the final focus-loop target.
-}
lastFocusTarget : { config | action : Maybe (Action msg) } -> String -> String
lastFocusTarget configuration dialogId =
    case configuration.action of
        Just _ ->
            actionButtonId dialogId

        Nothing ->
            cancelButtonId dialogId


{-| Focuses an element and reports completion.
-}
focus : (Msg -> msg) -> String -> Cmd msg
focus translate elementId =
    Dom.focus elementId
        |> Task.attempt (always (translate FinishedFocus))


{-| Routes a message through the Elm runtime.
-}
schedule : msg -> Cmd msg
schedule message =
    Task.succeed message
        |> Task.perform identity


{-| Returns accessible description attributes when present.
-}
descriptionAttributes : Maybe a -> String -> List (Attribute msg)
descriptionAttributes description dialogId =
    case description of
        Just _ ->
            [ attribute "aria-describedby" (descriptionId dialogId) ]

        Nothing ->
            []


{-| Returns the alert dialog size attribute value.
-}
sizeName : Size -> String
sizeName size =
    case size of
        Default ->
            "default"

        Small ->
            "sm"


{-| Returns the primary response identifier.
-}
actionButtonId : String -> String
actionButtonId dialogId =
    dialogId ++ "-action"


{-| Returns the cancellation response identifier.
-}
cancelButtonId : String -> String
cancelButtonId dialogId =
    dialogId ++ "-cancel"


{-| Returns the popup identifier.
-}
contentId : String -> String
contentId dialogId =
    dialogId ++ "-content"


{-| Returns the description identifier.
-}
descriptionId : String -> String
descriptionId dialogId =
    dialogId ++ "-description"


{-| Returns the title identifier.
-}
titleId : String -> String
titleId dialogId =
    dialogId ++ "-title"
