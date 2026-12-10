# Runs long work in an open Blender a step at a time, so its window stays alive and whoever asked need not wait:
#   kit_queue.run([function, function, ...], "<log file>")
# Each step is a function (or a (function, arguments...) tuple). What they print goes to the log, which ends in DONE or
# in the error that stopped it.

import bpy
import contextlib
import io
import time
import traceback

state = dict(steps=[], log=None, t=0.0)


def _say(text):
    with open(state["log"], "a", encoding="utf-8") as f:
        f.write(text)


def _tick():
    if not state["steps"]:
        _say("DONE %.0f s\n" % (time.time() - state["t"]))
        return None
    step = state["steps"].pop(0)
    fn, args = (step[0], step[1:]) if isinstance(step, tuple) else (step, ())
    out = io.StringIO()
    win = bpy.context.window_manager.windows[0]
    area = next((a for a in win.screen.areas if a.type == "VIEW_3D"), win.screen.areas[0])
    region = next(r for r in area.regions if r.type == "WINDOW")
    try:
        with contextlib.redirect_stdout(out), bpy.context.temp_override(window=win, area=area, region=region):
            fn(*args)
    except Exception:
        _say(out.getvalue() + "STOPPED\n" + traceback.format_exc())
        state["steps"] = []
        return None
    _say(out.getvalue())
    return 0.05


def run(steps, log):
    if state["steps"]:
        raise RuntimeError("still at work: %d steps to go" % len(state["steps"]))
    open(log, "w").close()
    state.update(steps=list(steps), log=log, t=time.time())
    bpy.app.timers.register(_tick, first_interval=0.2)
