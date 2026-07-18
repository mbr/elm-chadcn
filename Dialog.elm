module ChadCn.Dialog exposing
    ( Config
    , Model
    , Msg
    , close
    , footer
    , init
    , isOpen
    , new
    , open
    , subscriptions
    , update
    , view
    , withContent
    , withContentAttributes
    , withDescription
    , withInitialFocusId
    , withOnClose
    , withRestoreFocusId
    )

{-| Provides a shadcn Base UI and Nova-style dialog intended for extraction into a standalone package.
-}

import Browser.Dom as Dom
import Browser.Events
import ChadCn.Button as Button
import Html exposing (Attribute, Html, div, h2, p, span)
import Html.Attributes exposing (attribute, class, id, tabindex)
import Html.Events
import Json.Decode as Decode
import Process
import Svg exposing (path, svg)
import Svg.Attributes exposing (d, fill, stroke, strokeLinecap, strokeLinejoin, strokeWidth, viewBox)
import Task


{-| Describes a dialog and its contents.
-}
type Config msg
    = Config
        { content : List (Html msg)
        , contentAttributes : List (Attribute msg)
        , description : Maybe (List (Html msg))
        , initialFocusId : Maybe String
        , onClose : Maybe msg
        , restoreFocusId : Maybe String
        , title : List (Html msg)
        , translate : Msg -> msg
        }


{-| Holds dialog interaction state.
-}
type Model
    = Model State


{-| Holds internal dialog state.
-}
type alias State =
    { id : String
    , phase : Phase
    , transition : Int
    }


{-| Describes messages handled by a dialog.
-}
type Msg
    = CloseRequested
    | FinishedClosing Int
    | FinishedFocus
    | FocusedEnd
    | FocusedStart
    | PressedEscape


{-| Describes the dialog's rendering phase.
-}
type Phase
    = Closed
    | Open
    | Closing


{-| Creates closed dialog state with a stable DOM identifier.
-}
init : String -> Model
init dialogId =
    Model
        { id = dialogId
        , phase = Closed
        , transition = 0
        }


{-| Returns whether the dialog is open or closing.
-}
isOpen : Model -> Bool
isOpen (Model state) =
    state.phase /= Closed


{-| Creates a dialog configuration with an accessible title.
-}
new : (Msg -> msg) -> List (Html msg) -> Config msg
new translate title =
    Config
        { content = []
        , contentAttributes = []
        , description = Nothing
        , initialFocusId = Nothing
        , onClose = Nothing
        , restoreFocusId = Nothing
        , title = title
        , translate = translate
        }


{-| Sets the dialog's caller-owned content.
-}
withContent : List (Html msg) -> Config msg -> Config msg
withContent content (Config configuration) =
    Config { configuration | content = content }


{-| Adds native attributes to the dialog popup.
-}
withContentAttributes : List (Attribute msg) -> Config msg -> Config msg
withContentAttributes attributes (Config configuration) =
    Config
        { configuration
            | contentAttributes = configuration.contentAttributes ++ attributes
        }


{-| Sets supporting dialog text.
-}
withDescription : List (Html msg) -> Config msg -> Config msg
withDescription description (Config configuration) =
    Config { configuration | description = Just description }


{-| Sets the element focused when the dialog opens.
-}
withInitialFocusId : String -> Config msg -> Config msg
withInitialFocusId elementId (Config configuration) =
    Config { configuration | initialFocusId = Just elementId }


{-| Sets the message emitted after the dialog closes.
-}
withOnClose : msg -> Config msg -> Config msg
withOnClose message (Config configuration) =
    Config { configuration | onClose = Just message }


{-| Sets the element focused after the dialog closes.
-}
withRestoreFocusId : String -> Config msg -> Config msg
withRestoreFocusId elementId (Config configuration) =
    Config { configuration | restoreFocusId = Just elementId }


{-| Opens the dialog and moves focus into it.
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


{-| Starts closing the dialog.
-}
close : Config msg -> Model -> ( Model, Cmd msg )
close config model =
    beginClose config model


{-| Applies a dialog message.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update ((Config configuration) as config) message ((Model state) as model) =
    case message of
        CloseRequested ->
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
            , focus configuration.translate (closeButtonId state.id)
            )

        PressedEscape ->
            beginClose config model


{-| Subscribes to document-level dismissal while the dialog is open.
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
                            Decode.fail "Not a dialog dismissal key"
                    )
            )

    else
        Sub.none


{-| Renders a configured dialog.
-}
view : Model -> Config msg -> Html msg
view (Model state) ((Config configuration) as config) =
    div
        [ attribute "data-slot" "dialog"
        , class "contents"
        ]
        (if state.phase == Closed then
            []

         else
            [ viewPortal state config ]
        )


{-| Renders a Nova-style dialog footer.
-}
footer : List (Attribute msg) -> List (Html msg) -> Html msg
footer attributes content =
    div
        ([ attribute "data-slot" "dialog-footer"
         , class "cn-dialog-footer -mx-4 -mb-4 flex flex-col-reverse gap-2 sm:flex-row sm:justify-end"
         ]
            ++ attributes
        )
        content


{-| Starts an animated close transition when the dialog is open.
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


{-| Renders the dialog portal contents.
-}
viewPortal : State -> Config msg -> Html msg
viewPortal state ((Config configuration) as config) =
    div
        [ attribute "data-slot" "dialog-portal"
        , class "contents"
        ]
        [ div
            [ attribute "data-slot" "dialog-overlay"
            , class "cn-dialog-overlay fixed inset-0 isolate z-50"
            , phaseAttribute state.phase
            , Html.Events.onMouseDown (configuration.translate CloseRequested)
            ]
            []
        , viewPopup state config
        ]


{-| Renders the modal popup.
-}
viewPopup : State -> Config msg -> Html msg
viewPopup state (Config configuration) =
    div
        ([ id (contentId state.id)
         , attribute "data-slot" "dialog-content"
         , attribute "aria-labelledby" (titleId state.id)
         , attribute "aria-modal" "true"
         , attribute "role" "dialog"
         , class "cn-dialog-content fixed top-1/2 left-1/2 z-50 grid w-full max-w-[calc(100%-2rem)] -translate-x-1/2 -translate-y-1/2 gap-4 outline-none sm:max-w-sm"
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
            ++ [ viewCloseButton configuration.translate state.id
               , focusSentinel configuration.translate FocusedEnd
               ]
        )


{-| Renders the dialog heading.
-}
viewHeader : State -> { config | description : Maybe (List (Html msg)), title : List (Html msg) } -> Html msg
viewHeader state configuration =
    div
        [ attribute "data-slot" "dialog-header"
        , class "cn-dialog-header flex flex-col"
        ]
        ([ h2
            [ id (titleId state.id)
            , attribute "data-slot" "dialog-title"
            , class "cn-dialog-title"
            ]
            configuration.title
         ]
            ++ (case configuration.description of
                    Just description ->
                        [ p
                            [ id (descriptionId state.id)
                            , attribute "data-slot" "dialog-description"
                            , class "cn-dialog-description"
                            ]
                            description
                        ]

                    Nothing ->
                        []
               )
        )


{-| Renders the popup's close control.
-}
viewCloseButton : (Msg -> msg) -> String -> Html msg
viewCloseButton translate dialogId =
    Button.new
        [ closeIcon
        , span [ class "sr-only" ] [ Html.text "Close" ]
        ]
        |> Button.withAttributes
            [ id (closeButtonId dialogId)
            , attribute "data-slot" "dialog-close"
            , attribute "aria-label" "Close"
            , class "cn-dialog-close"
            ]
        |> Button.withOnClick (translate CloseRequested)
        |> Button.withSize Button.SmallIcon
        |> Button.withVariant Button.Ghost
        |> Button.view


{-| Renders an invisible focus-loop boundary.
-}
focusSentinel : (Msg -> msg) -> Msg -> Html msg
focusSentinel translate message =
    span
        [ class "fixed size-px overflow-hidden opacity-0"
        , tabindex 0
        , Html.Events.onFocus (translate message)
        ]
        []


{-| Renders the close icon.
-}
closeIcon : Html msg
closeIcon =
    svg
        [ attribute "aria-hidden" "true"
        , fill "none"
        , stroke "currentColor"
        , strokeLinecap "round"
        , strokeLinejoin "round"
        , strokeWidth "2"
        , viewBox "0 0 24 24"
        ]
        [ path [ d "M18 6 6 18" ] []
        , path [ d "m6 6 12 12" ] []
        ]


{-| Returns the initial focus target.
-}
initialFocusTarget : { config | initialFocusId : Maybe String } -> String -> String
initialFocusTarget configuration dialogId =
    Maybe.withDefault (closeButtonId dialogId) configuration.initialFocusId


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


{-| Returns the popup identifier.
-}
contentId : String -> String
contentId dialogId =
    dialogId ++ "-content"


{-| Returns the close control identifier.
-}
closeButtonId : String -> String
closeButtonId dialogId =
    dialogId ++ "-close"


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
