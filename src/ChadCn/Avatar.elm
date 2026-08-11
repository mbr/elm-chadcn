module ChadCn.Avatar exposing
    ( Config, Model, Msg, Size(..), init, new
    , withAttributes, withFallbackAttributes, withImage, withImageAttributes
    , withSize, update, view
    )

{-| Provides an avatar component.

The implementation follows the shadcn Base UI structure and Nova defaults.

@docs Config, Model, Msg, Size, init, new
@docs withAttributes, withFallbackAttributes, withImage, withImageAttributes
@docs withSize, update, view

-}

import Html exposing (Attribute, Html, img, span)
import Html.Attributes exposing (alt, attribute, class, classList, src)
import Html.Events exposing (on)
import Json.Decode as Decode
import Maybe.Extra


{-| Describes an avatar and its presentation.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , fallbackAttributes : List (Attribute msg)
        , fallbackContent : List (Html msg)
        , image : Maybe Image
        , imageAttributes : List (Attribute msg)
        , size : Size
        , translate : Msg -> msg
        }


{-| Describes an optional avatar image.
-}
type Image
    = Image
        { alternativeText : String
        , source : String
        }


{-| Holds avatar image loading state.
-}
type Model
    = Model
        { source : Maybe String
        , status : Maybe LoadingStatus
        }


{-| Describes events handled by an avatar.
-}
type Msg
    = FailedToLoad String
    | Loaded String


{-| Controls avatar dimensions.
-}
type Size
    = Default
    | Small
    | Large


{-| Describes the result of loading an avatar image.
-}
type LoadingStatus
    = Failed
    | Ready


{-| Creates avatar image loading state.
-}
init : Model
init =
    Model
        { source = Nothing
        , status = Nothing
        }


{-| Creates a default-sized avatar with caller-owned fallback content.
-}
new : (Msg -> msg) -> List (Html msg) -> Config msg
new translate fallbackContent =
    Config
        { attributes = []
        , fallbackAttributes = []
        , fallbackContent = fallbackContent
        , image = Nothing
        , imageAttributes = []
        , size = Default
        , translate = translate
        }


{-| Adds native attributes to the avatar root.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Adds native attributes to the avatar fallback.
-}
withFallbackAttributes : List (Attribute msg) -> Config msg -> Config msg
withFallbackAttributes attributes (Config configuration) =
    Config { configuration | fallbackAttributes = configuration.fallbackAttributes ++ attributes }


{-| Adds an image with alternative text to the avatar.
-}
withImage : String -> String -> Config msg -> Config msg
withImage source alternativeText (Config configuration) =
    Config
        { configuration
            | image =
                Just
                    (Image
                        { alternativeText = alternativeText
                        , source = source
                        }
                    )
        }


{-| Adds native attributes to the avatar image.
-}
withImageAttributes : List (Attribute msg) -> Config msg -> Config msg
withImageAttributes attributes (Config configuration) =
    Config { configuration | imageAttributes = configuration.imageAttributes ++ attributes }


{-| Sets the avatar dimensions.
-}
withSize : Size -> Config msg -> Config msg
withSize size (Config configuration) =
    Config { configuration | size = size }


{-| Applies an avatar image loading event.
-}
update : Msg -> Model -> Model
update msg (Model model) =
    case msg of
        FailedToLoad source ->
            Model
                { source = Just source
                , status = Just Failed
                }

        Loaded source ->
            Model
                { source = Just source
                , status = Just Ready
                }


{-| Renders a configured avatar.
-}
view : Model -> Config msg -> Html msg
view model (Config configuration) =
    span
        ([ attribute "data-slot" "avatar"
         , attribute "data-size" (sizeValue configuration.size)
         , class "group/avatar relative flex size-8 shrink-0 rounded-full select-none after:absolute after:inset-0 after:rounded-full after:border after:border-border after:mix-blend-darken data-[size=lg]:size-10 data-[size=sm]:size-6 dark:after:mix-blend-lighten"
         ]
            ++ configuration.attributes
        )
        (viewImage model configuration
            ++ viewFallback model configuration
        )


{-| Renders the configured image while allowing it to load behind the fallback.
-}
viewImage : Model -> { configuration | image : Maybe Image, imageAttributes : List (Attribute msg), translate : Msg -> msg } -> List (Html msg)
viewImage model configuration =
    configuration.image
        |> Maybe.map
            (\(Image image) ->
                img
                    ([ attribute "data-slot" "avatar-image"
                     , class "aspect-square size-full rounded-full object-cover"
                     , classList [ ( "hidden", not (imageIsReady image.source model) ) ]
                     , alt image.alternativeText
                     , src image.source
                     , on "error" (Decode.succeed (configuration.translate (FailedToLoad image.source)))
                     , on "load" (Decode.succeed (configuration.translate (Loaded image.source)))
                     ]
                        ++ configuration.imageAttributes
                    )
                    []
            )
        |> Maybe.Extra.toList


{-| Renders fallback content until the configured image is ready.
-}
viewFallback : Model -> { configuration | fallbackAttributes : List (Attribute msg), fallbackContent : List (Html msg), image : Maybe Image } -> List (Html msg)
viewFallback model configuration =
    if configuredImageIsReady configuration.image model then
        []

    else
        [ span
            ([ attribute "data-slot" "avatar-fallback"
             , class "flex size-full items-center justify-center rounded-full bg-muted text-sm text-muted-foreground group-data-[size=sm]/avatar:text-xs"
             ]
                ++ configuration.fallbackAttributes
            )
            configuration.fallbackContent
        ]


{-| Returns whether the configured image has loaded successfully.
-}
configuredImageIsReady : Maybe Image -> Model -> Bool
configuredImageIsReady image model =
    case image of
        Just (Image imageConfiguration) ->
            imageIsReady imageConfiguration.source model

        Nothing ->
            False


{-| Returns whether one image source has loaded successfully.
-}
imageIsReady : String -> Model -> Bool
imageIsReady source (Model model) =
    model.source == Just source && model.status == Just Ready


{-| Returns the HTML data value for an avatar size.
-}
sizeValue : Size -> String
sizeValue size =
    case size of
        Default ->
            "default"

        Small ->
            "sm"

        Large ->
            "lg"
