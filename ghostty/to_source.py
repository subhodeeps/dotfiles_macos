#!/usr/bin/env python3
"""Move the micro in the same Ghostty tab to a line: to_source.py LINE. bookokrat calls it (synctex_editor in its config).

Ghostty has no remote control codes, so it is asked with AppleScript. kitty/to_source.py does the same in Kitty.
"""
import os
import subprocess
import sys

# The names end in "Tty" and so on because words such as "editors" have a meaning of their own in AppleScript.
SCRIPT = '''
on run {ownTty, microTtys, lineNumber}
    tell application "Ghostty"
        repeat with aWindow in windows
            repeat with aTab in tabs of aWindow
                set isHere to false
                set microPane to missing value
                repeat with aPane in terminals of aTab
                    set paneTty to (tty of aPane) as text
                    if paneTty is ownTty then set isHere to true
                    if microTtys contains (paneTty & ",") then set microPane to contents of aPane
                end repeat
                if isHere and microPane is not missing value then
                    send key "e" modifiers "control" to microPane
                    input text ("goto " & lineNumber) to microPane
                    send key "enter" to microPane
                    focus microPane
                    return
                end if
            end repeat
        end repeat
    end tell
end run
'''


def terminals(*choice):
    """The terminals of some processes, as /dev/ttys001,/dev/ttys002,"""
    names = subprocess.run(['ps', '-o', 'tty=', *choice], capture_output=True, text=True).stdout.split()
    return ''.join(f'/dev/{name},' for name in names)


micros = subprocess.run(['pgrep', '-x', 'micro'], capture_output=True, text=True).stdout.split()
if micros:
    own = terminals('-p', str(os.getpid())).rstrip(',')
    sys.exit(subprocess.run(['osascript', '-e', SCRIPT, own, terminals('-p', ','.join(micros)), str(int(sys.argv[1]))],
                            stdout=subprocess.DEVNULL).returncode)
