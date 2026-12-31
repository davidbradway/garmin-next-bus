import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

module InstinctLayout {
    function enabled() as Boolean {
        return (System has :SCREEN_SHAPE_SEMI_OCTAGON)
            && System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_SEMI_OCTAGON;
    }

    function subscreen() as Graphics.BoundingBox? {
        return (WatchUi has :getSubscreen) ? WatchUi.getSubscreen() : null;
    }

    function mainWidth(dc as Graphics.Dc) as Number {
        var width = dc.getWidth();
        var height = dc.getHeight();
        // On the 2S, the reported width includes pixels that only exist in the sub-screen.
        return width > height ? height : width;
    }
}
