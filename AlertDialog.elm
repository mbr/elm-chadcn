module ChadCn.AlertDialog exposing
    ( Config
    , Model
    , Msg
    , Size(..)
    , close
    , init
    , isOpen
    , new
    , open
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
    , withOnClose
    , withRestoreFocusId
    , withSize
    )

{-| Provides a shadcn Base UI and Nova-style alert dialog intended for extraction into a standalone package.
-}

import Browser.Dom as Dom
import Browser.Events
import ChadCn.Button as Button
import Html exposing (Attribute, Html, div, h2, p, text)
import Html.Attributes exposing (attribute, class, id, tabindex)
import Html.Events
import Json.Decode as Decode
import Process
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
        , initialFocusId : Maybe String
        , media : Maybe (List (Html msg))
        , onClose : Maybe msg
        , restoreFocusId : Maybe String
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


{-| Holds alert dialog interaction state.
-}
type Model
    = Model State


{-| Holds internal alert dialog state.
-}
type alias State =
    { id : String
    , phase : Phase
    , transition : Int
    }


{-| Describes events handled by an alert dialog.
-}
type Msg
    = CancelPressed
    | FinishedClosing Int
    | FinishedFocus
    | FocusedEnd
    | FocusedStart
    | PressedEscape


{-| Controls the alert dialog's constrained width.
-}
type Size
    = Default
    | Small


{-| Describes the alert dialog's rendering phase.
-}
type Phase
    = Closed
    | Open
    | Closing


{-| Creates closed alert dialog state with a stable DOM identifier.
-}
init : String -> Model
init dialogId =
    Model
        { id = dialogId
        , phase = Closed
        , transition = 0
        }


{-| Returns whether the alert dialog is open or closing.
-}
isOpen : Model -> Bool
isOpen (Model state) =
    state.phase /= Closed


{-| Creates an alert dialog configuration with an accessible title.
-}
new : (Msg -> msg) -> List (Html msg) -> Config msg
new translate title =
    Config
        { action = Nothing
        , cancelAttributes = []
        , cancelContent = [ text "Cancel" ]
        , content = []
        , contentAttributes = []
        , description = Nothing
        , initialFocusId = Nothing
        , media = Nothing
        , onClose = Nothing
        , restoreFocusId = Nothing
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


{-| Sets the element focused when the alert dialog opens.
-}
withInitialFocusId : String -> Config msg -> Config msg
withInitialFocusId elementId (Config configuration) =
    Config { configuration | initialFocusId = Just elementId }


{-| Sets media rendered with the alert dialog heading.
-}
withMedia : List (Html msg) -> Config msg -> Config msg
withMedia media (Config configuration) =
    Config { configuration | media = Just media }


{-| Sets the message emitted after the alert dialog closes.
-}
withOnClose : msg -> Config msg -> Config msg
withOnClose message (Config configuration) =
    Config { configuration | onClose = Just message }


{-| Sets the element focused after the alert dialog closes.
-}
withRestoreFocusId : String -> Config msg -> Config msg
withRestoreFocusId elementId (Config configuration) =
    Config { configuration | restoreFocusId = Just elementId }


{-| Sets the alert dialog's constrained width.
-}
withSize : Size -> Config msg -> Config msg
withSize size (Config configuration) =
    Config { configuration | size = size }


{-| Opens the alert dialog and moves focus to its safe response.
-}
open : Config msg -> Model -> ( Model, Cmd msg )
open (Config configuration) (Model state) =
    let
        openedState =
            { state
                | phase = Open
                , transition = state.transition + 1
            }
    in
    ( Model openedState
    , focus configuration.translate (initialFocusTarget configuration openedState.id)
    )


{-| Starts closing the alert dialog.
-}
close : Config msg -> Model -> ( Model, Cmd msg )
close config model =
    beginClose config model


{-| Applies an alert dialog event.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update ((Config configuration) as config) message ((Model state) as model) =
    case message of
        CancelPressed ->
            beginClose config model

        FinishedClosing transition ->
            if state.phase == Closing && state.transition == transition then
                ( Model { state | phase = Closed }
                , Cmd.batch
                    [ restoreFocus configuration
                    , configuration.onClose
                        |> Maybe.map schedule
                        |> Maybe.withDefault Cmd.none
                    ]
                )

            else
                ( model, Cmd.none )

        FinishedFocus ->
            ( model, Cmd.none )

        FocusedEnd ->
            ( model
            , focus configuration.translate (initialFocusTarget configuration state.id)
            )

        FocusedStart ->
            ( model
            , focus configuration.translate (lastFocusTarget configuration state.id)
            )

        PressedEscape ->
            beginClose config model


{-| Subscribes to keyboard cancellation while the alert dialog is open.
-}
subscriptions : Config msg -> Model -> Sub msg
subscriptions (Config configuration) (Model state) =
    if state.phase == Open then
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

    else
        Sub.none


{-| Renders the alert dialog.
-}
view : Model -> Config msg -> Html msg
view (Model state) ((Config configuration) as config) =
    div
        [ attribute "data-slot" "alert-dialog"
        , class "contents"
        ]
        (if state.phase == Closed then
            []

         else
            [ viewPortal state config ]
        )


{-| Starts an animated close transition.
-}
beginClose : Config msg -> Model -> ( Model, Cmd msg )
beginClose (Config configuration) ((Model state) as model) =
    if state.phase == Open then
        let
            transition =
                state.transition + 1
        in
        ( Model
            { state
                | phase = Closing
                , transition = transition
            }
        , Process.sleep 100
            |> Task.perform (always (configuration.translate (FinishedClosing transition)))
        )

    else
        ( model, Cmd.none )


{-| Renders the alert dialog portal contents.
-}
viewPortal : State -> Config msg -> Html msg
viewPortal state ((Config configuration) as config) =
    div
        [ attribute "data-slot" "alert-dialog-portal"
        , class "contents"
        ]
        [ div
            [ attribute "data-slot" "alert-dialog-overlay"
            , class "cn-alert-dialog-overlay fixed inset-0 isolate z-50"
            , phaseAttribute state.phase
            ]
            []
        , viewPopup state config
        ]


{-| Renders the modal alert dialog popup.
-}
viewPopup : State -> Config msg -> Html msg
viewPopup state (Config configuration) =
    div
        ([ id (contentId state.id)
         , attribute "data-slot" "alert-dialog-content"
         , attribute "data-size" (sizeName configuration.size)
         , attribute "aria-labelledby" (titleId state.id)
         , attribute "aria-modal" "true"
         , attribute "role" "alertdialog"
         , class "cn-alert-dialog-content group/alert-dialog-content fixed top-1/2 left-1/2 z-50 grid w-full -translate-x-1/2 -translate-y-1/2 outline-none"
         , phaseAttribute state.phase
         , tabindex -1
         ]
            ++ descriptionAttributes configuration.description state.id
            ++ configuration.contentAttributes
        )
        ([ focusSentinel configuration.translate FocusedStart
         , viewHeader state configuration
         ]
            ++ configuration.content
            ++ [ viewFooter state configuration
               , focusSentinel configuration.translate FocusedEnd
               ]
        )


{-| Renders the alert dialog heading.
-}
viewHeader : State -> { config | description : Maybe (List (Html msg)), media : Maybe (List (Html msg)), title : List (Html msg) } -> Html msg
viewHeader state configuration =
    div
        [ attribute "data-slot" "alert-dialog-header"
        , class "cn-alert-dialog-header"
        ]
        (viewMedia configuration.media
            ++ [ h2
                    [ id (titleId state.id)
                    , attribute "data-slot" "alert-dialog-title"
                    , class "cn-alert-dialog-title cn-font-heading"
                    ]
                    configuration.title
               ]
            ++ viewDescription state.id configuration.description
        )


{-| Renders optional alert dialog media.
-}
viewMedia : Maybe (List (Html msg)) -> List (Html msg)
viewMedia media =
    case media of
        Just content ->
            [ div
                [ attribute "data-slot" "alert-dialog-media"
                , class "cn-alert-dialog-media"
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
                , class "cn-alert-dialog-description"
                ]
                content
            ]

        Nothing ->
            []


{-| Renders explicit alert dialog responses.
-}
viewFooter : State -> { config | action : Maybe (Action msg), cancelAttributes : List (Attribute msg), cancelContent : List (Html msg), translate : Msg -> msg } -> Html msg
viewFooter state configuration =
    div
        [ attribute "data-slot" "alert-dialog-footer"
        , class "cn-alert-dialog-footer flex flex-col-reverse gap-2 group-data-[size=sm]/alert-dialog-content:grid group-data-[size=sm]/alert-dialog-content:grid-cols-2 sm:flex-row sm:justify-end"
        ]
        (viewCancel state configuration :: viewAction state configuration.action)


{-| Renders the alert dialog cancellation response.
-}
viewCancel : State -> { config | cancelAttributes : List (Attribute msg), cancelContent : List (Html msg), translate : Msg -> msg } -> Html msg
viewCancel state configuration =
    Button.new configuration.cancelContent
        |> Button.withAttributes
            ([ id (cancelButtonId state.id)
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
viewAction : State -> Maybe (Action msg) -> List (Html msg)
viewAction state action =
    case action of
        Just (Action configuration) ->
            [ Button.new configuration.content
                |> Button.withAttributes
                    ([ id (actionButtonId state.id)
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


{-| Restores focus when a configured target exists.
-}
restoreFocus : { config | restoreFocusId : Maybe String, translate : Msg -> msg } -> Cmd msg
restoreFocus configuration =
    configuration.restoreFocusId
        |> Maybe.map (focus configuration.translate)
        |> Maybe.withDefault Cmd.none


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


{-| Returns the state marker used by Nova animations.
-}
phaseAttribute : Phase -> Attribute msg
phaseAttribute phase =
    case phase of
        Closed ->
            attribute "data-closed" ""

        Open ->
            attribute "data-open" ""

        Closing ->
            attribute "data-closed" ""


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
