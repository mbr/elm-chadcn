module ChadCn.Popup.Types exposing (Align(..), Side(..))

{-| Defines alignment and side values shared by anchored popup components.

@docs Align, Side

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
