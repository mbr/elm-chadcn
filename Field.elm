module ChadCn.Field exposing
    ( Config
    , Orientation(..)
    , new
    , view
    , withAttributes
    , withInvalid
    , withOrientation
    )

{-| Provides a reusable field component intended for extraction into a standalone package.
-}

import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (attribute, class)


{-| Describes a field and its content.
-}
type Config msg
    = Config
        { attributes : List (Attribute msg)
        , content : List (Html msg)
        , invalid : Bool
        , orientation : Orientation
        }


{-| Describes the layout of a field.
-}
type Orientation
    = Vertical
    | Horizontal
    | Responsive


{-| Creates a vertical field with caller-owned content.
-}
new : List (Html msg) -> Config msg
new content =
    Config
        { attributes = []
        , content = content
        , invalid = False
        , orientation = Vertical
        }


{-| Adds native attributes to the field.
-}
withAttributes : List (Attribute msg) -> Config msg -> Config msg
withAttributes attributes (Config configuration) =
    Config { configuration | attributes = configuration.attributes ++ attributes }


{-| Sets whether the field is invalid.
-}
withInvalid : Bool -> Config msg -> Config msg
withInvalid invalid (Config configuration) =
    Config { configuration | invalid = invalid }


{-| Sets the field layout.
-}
withOrientation : Orientation -> Config msg -> Config msg
withOrientation orientation (Config configuration) =
    Config { configuration | orientation = orientation }


{-| Renders a configured field.
-}
view : Config msg -> Html msg
view (Config configuration) =
    div
        ([ attribute "data-orientation" (orientationName configuration.orientation)
         , attribute "data-slot" "field"
         , attribute "role" "group"
         , class "cn-field data-[invalid=true]:text-destructive gap-2 group/field flex w-full"
         , class (orientationClasses configuration.orientation)
         ]
            ++ invalidAttributes configuration.invalid
            ++ configuration.attributes
        )
        configuration.content


{-| Returns attributes for an invalid field.
-}
invalidAttributes : Bool -> List (Attribute msg)
invalidAttributes invalid =
    if invalid then
        [ attribute "data-invalid" "true" ]

    else
        []


{-| Returns the data attribute value for an orientation.
-}
orientationName : Orientation -> String
orientationName orientation =
    case orientation of
        Vertical ->
            "vertical"

        Horizontal ->
            "horizontal"

        Responsive ->
            "responsive"


{-| Returns classes for a field orientation.
-}
orientationClasses : Orientation -> String
orientationClasses orientation =
    case orientation of
        Vertical ->
            "cn-field-orientation-vertical flex-col *:w-full [&>.sr-only]:w-auto"

        Horizontal ->
            "cn-field-orientation-horizontal flex-row items-center has-[>[data-slot=field-content]]:items-start *:data-[slot=field-label]:flex-auto has-[>[data-slot=field-content]]:[&>[role=checkbox],[role=radio]]:mt-px"

        Responsive ->
            "cn-field-orientation-responsive flex-col *:w-full @md/field-group:flex-row @md/field-group:items-center @md/field-group:*:w-auto @md/field-group:has-[>[data-slot=field-content]]:items-start @md/field-group:*:data-[slot=field-label]:flex-auto [&>.sr-only]:w-auto @md/field-group:has-[>[data-slot=field-content]]:[&>[role=checkbox],[role=radio]]:mt-px"
