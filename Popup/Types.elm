module ChadCn.Popup.Types exposing
    ( Align(..)
    , Side(..)
    )

{-| Provides shared anchored-popup configuration values.
-}


{-| Controls popup alignment along its anchor.
-}
type Align
    = Start
    | Center
    | End


{-| Controls the preferred side of an anchored popup.
-}
type Side
    = Top
    | Bottom
    | Left
    | Right
