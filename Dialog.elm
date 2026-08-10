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
    , withCloseButton
    , withContent
    , withContentAttributes
    , withDescription
    , withInitialFocusId
    , withOnClose
    , withRestoreFocusId
    , withVisuallyHiddenHeader
    )

{-| Provides a shadcn Base UI and Nova-style dialog intended for extraction into a standalone package.
-}

import Browser.Dom as Dom
import Browser.Events
import ChadCn.Button as Button
import ChadCn.Icon as Icon
import Html exposing (Attribute, Html, div, h2, p, span)
import Html.Attributes exposing (attribute, class, classList, id, tabindex)
import Html.Events
import Json.Decode as Decode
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
        , showCloseButton : Bool
        , title : List (Html msg)
        , translate : Msg -> msg
        , visuallyHiddenHeader : Bool
        }


{-| Holds dialog interaction state.
-}
type Model
    = Model State


{-| Holds internal dialog state.
-}
type alias State =
    { id : String
    , open : Bool
    }


{-| Describes messages handled by a dialog.
-}
type Msg
    = CloseRequested
    | FinishedFocus
    | FocusedEnd
    | FocusedStart
    | PressedEscape


{-| Creates closed dialog state with a stable DOM identifier.
-}
init : String -> Model
init dialogId =
    Model
        { id = dialogId
        , open = False
        }


{-| Returns whether the dialog is open.
-}
isOpen : Model -> Bool
isOpen (Model state) =
    state.open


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
        , showCloseButton = True
        , title = title
        , translate = translate
        , visuallyHiddenHeader = False
        }


{-| Controls whether the dialog renders its close control.
-}
withCloseButton : Bool -> Config msg -> Config msg
withCloseButton showCloseButton (Config configuration) =
    Config { configuration | showCloseButton = showCloseButton }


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


{-| Controls whether the dialog header is only exposed to assistive technology.
-}
withVisuallyHiddenHeader : Bool -> Config msg -> Config msg
withVisuallyHiddenHeader visuallyHidden (Config configuration) =
    Config { configuration | visuallyHiddenHeader = visuallyHidden }


{-| Opens the dialog and moves focus into it.
-}
open : Config msg -> Model -> ( Model, Cmd msg )
open (Config configuration) (Model state) =
    ( Model { state | open = True }
    , focus configuration.translate (initialFocusTarget configuration state.id)
    )


{-| Closes the dialog immediately.
-}
close : Config msg -> Model -> ( Model, Cmd msg )
close (Config configuration) ((Model state) as model) =
    if state.open then
        ( Model { state | open = False }
        , Cmd.batch
            [ restoreFocus configuration
            , configuration.onClose
                |> Maybe.map schedule
                |> Maybe.withDefault Cmd.none
            ]
        )

    else
        ( model, Cmd.none )


{-| Applies a dialog message.
-}
update : Config msg -> Msg -> Model -> ( Model, Cmd msg )
update ((Config configuration) as config) message model =
    case message of
        CloseRequested ->
            close config model

        FinishedFocus ->
            ( model, Cmd.none )

        FocusedEnd ->
            let
                (Model state) =
                    model
            in
            ( model
            , focus configuration.translate (initialFocusTarget configuration state.id)
            )

        FocusedStart ->
            let
                (Model state) =
                    model
            in
            ( model
            , focus configuration.translate (lastFocusTarget configuration state.id)
            )

        PressedEscape ->
            close config model


{-| Subscribes to document-level dismissal while the dialog is open.
-}
subscriptions : Config msg -> Model -> Sub msg
subscriptions (Config configuration) (Model state) =
    if state.open then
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
        (if state.open then
            [ viewPortal state config ]

         else
            []
        )


{-| Renders a Nova-style dialog footer.
-}
footer : List (Attribute msg) -> List (Html msg) -> Html msg
footer attributes content =
    div
        ([ attribute "data-slot" "dialog-footer"
         , class "cn-dialog-footer bg-muted/50 rounded-b-xl border-t p-4 -mx-4 -mb-4 flex flex-col-reverse gap-2 sm:flex-row sm:justify-end"
         ]
            ++ attributes
        )
        content


{-| Renders the dialog portal contents.
-}
viewPortal : State -> Config msg -> Html msg
viewPortal state ((Config configuration) as config) =
    -- TODO: Restore the removed overlay and content entry animations without external CSS.
    div
        [ attribute "data-slot" "dialog-portal"
        , class "contents"
        ]
        [ div
            [ attribute "data-slot" "dialog-overlay"
            , attribute "data-open" ""
            , class "cn-dialog-overlay bg-black/10 supports-backdrop-filter:backdrop-blur-xs fixed inset-0 isolate z-50"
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
         , attribute "data-open" ""
         , attribute "aria-labelledby" (titleId state.id)
         , attribute "aria-modal" "true"
         , attribute "role" "dialog"
         , class "cn-dialog-content bg-popover text-popover-foreground ring-foreground/10 rounded-xl p-4 text-sm ring-1 fixed top-1/2 left-1/2 z-50 grid w-full max-w-[calc(100%-2rem)] -translate-x-1/2 -translate-y-1/2 gap-4 outline-none sm:max-w-sm"
         , tabindex -1
         ]
            ++ descriptionAttributes configuration.description state.id
            ++ configuration.contentAttributes
        )
        ([ focusSentinel configuration.translate FocusedStart
         , viewHeader state configuration
         ]
            ++ configuration.content
            ++ viewCloseButton configuration state.id
            ++ [ focusSentinel configuration.translate FocusedEnd ]
        )


{-| Renders the dialog heading.
-}
viewHeader :
    State
    ->
        { config
            | description : Maybe (List (Html msg))
            , title : List (Html msg)
            , visuallyHiddenHeader : Bool
        }
    -> Html msg
viewHeader state configuration =
    div
        [ attribute "data-slot" "dialog-header"
        , class "cn-dialog-header gap-2 flex flex-col"
        , classList [ ( "sr-only", configuration.visuallyHiddenHeader ) ]
        ]
        ([ h2
            [ id (titleId state.id)
            , attribute "data-slot" "dialog-title"
            , class "cn-dialog-title text-base leading-none font-medium"
            ]
            configuration.title
         ]
            ++ (case configuration.description of
                    Just description ->
                        [ p
                            [ id (descriptionId state.id)
                            , attribute "data-slot" "dialog-description"
                            , class "cn-dialog-description text-muted-foreground *:[a]:hover:text-foreground text-sm *:[a]:underline *:[a]:underline-offset-3"
                            ]
                            description
                        ]

                    Nothing ->
                        []
               )
        )


{-| Renders the popup's optional close control.
-}
viewCloseButton :
    { config | showCloseButton : Bool, translate : Msg -> msg }
    -> String
    -> List (Html msg)
viewCloseButton configuration dialogId =
    if configuration.showCloseButton then
        [ Button.new
            [ Icon.render Icon.X
            , span [ class "sr-only" ] [ Html.text "Close" ]
            ]
            |> Button.withAttributes
                [ id (closeButtonId dialogId)
                , attribute "data-slot" "dialog-close"
                , attribute "aria-label" "Close"
                , class "cn-dialog-close absolute top-2 right-2"
                ]
            |> Button.withOnClick (configuration.translate CloseRequested)
            |> Button.withSize Button.SmallIcon
            |> Button.withVariant Button.Ghost
            |> Button.view
        ]

    else
        []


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


{-| Returns the initial focus target.
-}
initialFocusTarget :
    { config | initialFocusId : Maybe String, showCloseButton : Bool }
    -> String
    -> String
initialFocusTarget configuration dialogId =
    configuration.initialFocusId
        |> Maybe.withDefault
            (if configuration.showCloseButton then
                closeButtonId dialogId

             else
                contentId dialogId
            )


{-| Returns the final focus-loop target.
-}
lastFocusTarget :
    { config | initialFocusId : Maybe String, showCloseButton : Bool }
    -> String
    -> String
lastFocusTarget configuration dialogId =
    if configuration.showCloseButton then
        closeButtonId dialogId

    else
        initialFocusTarget configuration dialogId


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


{-| Returns accessible description attributes when present.
-}
descriptionAttributes : Maybe a -> String -> List (Attribute msg)
descriptionAttributes description dialogId =
    case description of
        Just _ ->
            [ attribute "aria-describedby" (descriptionId dialogId) ]

        Nothing ->
            []


{-| Returns the dialog popup identifier.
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
