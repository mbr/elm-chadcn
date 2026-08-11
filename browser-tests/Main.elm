module Main exposing (main)

import Browser
import ChadCn.AlertDialog as AlertDialog
import ChadCn.Dialog as Dialog
import ChadCn.DropdownMenu as DropdownMenu
import ChadCn.Popup.Types as Popup
import ChadCn.Select as Select
import Html exposing (Html, button, div, input, text)
import Html.Attributes exposing (id, style, type_)
import Html.Events exposing (onClick)


type alias Model =
    { alertOpen : Bool
    , dialog : Dialog.Model
    , dropdown : DropdownMenu.Model
    , result : String
    , select : Select.Model
    }


type Msg
    = ActionChosen
    | AlertCancelled
    | AlertMessage AlertDialog.Msg
    | CloseDialogResult
    | DialogMessage Dialog.Msg
    | DropdownMessage DropdownMenu.Msg
    | DropdownSelected String
    | OpenAlert
    | OpenDialog
    | SelectChanged String
    | SelectMessage Select.Msg


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , subscriptions = subscriptions
        , update = update
        , view = view
        }


init : () -> ( Model, Cmd Msg )
init _ =
    ( { alertOpen = False
      , dialog = Dialog.init "dialog-test"
      , dropdown = DropdownMenu.init "dropdown-test"
      , result = "ready"
      , select = Select.init "select-test" (Just "gamma")
      }
    , Cmd.none
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update message model =
    case message of
        ActionChosen ->
            ( { model | alertOpen = False, result = "alert:action" }, Cmd.none )

        AlertCancelled ->
            ( { model | alertOpen = False, result = "alert:cancel" }, Cmd.none )

        AlertMessage alertMessage ->
            ( model, AlertDialog.update alertConfig alertMessage )

        CloseDialogResult ->
            ( { model | result = "dialog:closed" }, Cmd.none )

        DialogMessage dialogMessage ->
            let
                ( nextDialog, command ) =
                    Dialog.update dialogConfig dialogMessage model.dialog
            in
            ( { model | dialog = nextDialog }, command )

        DropdownMessage dropdownMessage ->
            let
                ( nextDropdown, command ) =
                    DropdownMenu.update dropdownConfig dropdownMessage model.dropdown
            in
            ( { model | dropdown = nextDropdown }, command )

        DropdownSelected value ->
            ( { model | result = "dropdown:" ++ value }, Cmd.none )

        OpenAlert ->
            ( { model | alertOpen = True }, AlertDialog.focusInitial alertConfig )

        OpenDialog ->
            let
                ( nextDialog, command ) =
                    Dialog.open dialogConfig model.dialog
            in
            ( { model | dialog = nextDialog }, command )

        SelectChanged value ->
            ( { model | result = "select:" ++ value }, Cmd.none )

        SelectMessage selectMessage ->
            let
                ( nextSelect, command ) =
                    Select.update selectConfig selectMessage model.select
            in
            ( { model | select = nextSelect }, command )


subscriptions : Model -> Sub Msg
subscriptions model =
    Sub.batch
        [ DropdownMenu.subscriptions dropdownConfig model.dropdown
        , Select.subscriptions selectConfig model.select
        , Dialog.subscriptions dialogConfig model.dialog
        , if model.alertOpen then
            AlertDialog.subscriptions alertConfig

          else
            Sub.none
        ]


view : Model -> Html Msg
view model =
    div []
        [ DropdownMenu.view model.dropdown dropdownConfig
        , Select.view model.select selectConfig
        , button
            [ id "open-dialog"
            , type_ "button"
            , style "position" "fixed"
            , style "left" "20px"
            , style "top" "300px"
            , onClick OpenDialog
            ]
            [ text "Open dialog" ]
        , Dialog.view model.dialog dialogConfig
        , button
            [ id "open-alert"
            , type_ "button"
            , style "position" "fixed"
            , style "left" "140px"
            , style "top" "300px"
            , onClick OpenAlert
            ]
            [ text "Open alert" ]
        , if model.alertOpen then
            AlertDialog.view alertConfig

          else
            text ""
        , div [ id "result" ] [ text model.result ]
        ]


dropdownConfig : DropdownMenu.Config Msg
dropdownConfig =
    DropdownMenu.new DropdownMessage
        (\attributes ->
            button
                (attributes
                    ++ [ type_ "button"
                       , style "position" "fixed"
                       , style "left" "120px"
                       , style "top" "100px"
                       , style "width" "100px"
                       , style "height" "30px"
                       ]
                )
                [ text "Dropdown" ]
        )
        |> DropdownMenu.withAlign Popup.Start
        |> DropdownMenu.withAlignOffset 7
        |> DropdownMenu.withSide Popup.Bottom
        |> DropdownMenu.withSideOffset 3
        |> DropdownMenu.withContent
            [ DropdownMenu.group []
                [ DropdownMenu.label [] [ text "Primary" ]
                , dropdownItem "alpha" False
                , dropdownItem "beta" True
                , DropdownMenu.group []
                    [ DropdownMenu.label [] [ text "Nested" ]
                    , dropdownItem "gamma" False
                    ]
                ]
            , DropdownMenu.separator []
            , DropdownMenu.group []
                [ DropdownMenu.label [] [ text "Secondary" ]
                , dropdownItem "delta" False
                ]
            ]


dropdownItem : String -> Bool -> DropdownMenu.Entry Msg
dropdownItem value disabled =
    DropdownMenu.newItem value (DropdownSelected value) [ text value ]
        |> DropdownMenu.withItemDisabled disabled
        |> DropdownMenu.item


selectConfig : Select.Config Msg
selectConfig =
    Select.new SelectMessage SelectChanged
        |> Select.withAlign Popup.End
        |> Select.withAlignOffset 6
        |> Select.withSide Popup.Right
        |> Select.withSideOffset 4
        |> Select.withTriggerAttributes
            [ style "position" "fixed"
            , style "left" "400px"
            , style "top" "100px"
            , style "width" "100px"
            , style "height" "30px"
            ]
        |> Select.withContent
            [ Select.group []
                [ Select.label [] [ text "Primary" ]
                , selectItem "alpha" False
                , selectItem "beta" True
                , Select.group []
                    [ Select.label [] [ text "Nested" ]
                    , selectItem "gamma" False
                    ]
                ]
            , Select.separator []
            , Select.group []
                [ Select.label [] [ text "Secondary" ]
                , selectItem "delta" False
                , selectItem "epsilon" False
                , selectItem "zeta" False
                , selectItem "eta" False
                , selectItem "theta" False
                ]
            ]


selectItem : String -> Bool -> Select.Entry Msg
selectItem value disabled =
    Select.newItem value value
        |> Select.withItemContent [ text value ]
        |> Select.withItemDisabled disabled
        |> Select.item


dialogConfig : Dialog.Config Msg
dialogConfig =
    Dialog.new DialogMessage [ text "Dialog title" ]
        |> Dialog.withContent
            [ input [ id "dialog-input", type_ "text" ] []
            , button [ id "dialog-secondary", type_ "button" ] [ text "Secondary" ]
            ]
        |> Dialog.withInitialFocusId "dialog-input"
        |> Dialog.withOnClose CloseDialogResult
        |> Dialog.withRestoreFocusId "open-dialog"


alertConfig : AlertDialog.Config Msg
alertConfig =
    AlertDialog.new "alert-test" AlertMessage AlertCancelled [ text "Alert title" ]
        |> AlertDialog.withContent [ text "Alert content" ]
        |> AlertDialog.withAction ActionChosen [ text "Confirm" ]
