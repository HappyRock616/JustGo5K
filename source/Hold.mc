import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Press-and-hold confirmation. Fills over `ms`, calls `target.sym()` when
// complete, resets if released early. The target is held weakly: the view owns
// the Hold and the delegate owns the view, so a strong reference back to the
// delegate would be a cycle that Monkey C's reference counting never frees.
class Hold {
    var ms as Number;
    var target as WeakReference;
    var sym as Symbol;
    var started as Number = 0;
    var active as Boolean = false;
    var timer as Timer.Timer or Null = null;

    function initialize(durationMs as Number, obj as Object, fn as Symbol) {
        ms = durationMs;
        target = obj.weak();
        sym = fn;
    }

    function start() as Void {
        if (active) { return; }
        active = true;
        started = System.getTimer();
        timer = new Timer.Timer();
        timer.start(method(:tick), 1000, true);
    }

    function cancel() as Void {
        active = false;
        if (timer != null) { timer.stop(); timer = null; }
        WatchUi.requestUpdate();
    }

    function frac() as Float {
        if (!active) { return 0.0; }
        var f = (System.getTimer() - started).toFloat() / ms;
        return f > 1.0 ? 1.0 : f;
    }

    function tick() as Void {
        WatchUi.requestUpdate();
        if (frac() >= 1.0) {
            cancel();
            var t = target.get();
            if (t != null) { (t as Object).method(sym).invoke(); }
        }
    }
}
