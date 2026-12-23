#!/usr/bin/env python3
"""Take the pictures of the LaTeX setup: micro, the build and the PDF in bookokrat, in three splits of one window.

    utils/screenshot-latex.py kitty             demo/latex_kitty_spacemacs.png and demo/latex_kitty_snow.png, about 40 seconds
    utils/screenshot-latex.py ghostty           the same in Ghostty: demo/latex_ghostty_*.png
    utils/screenshot-latex.py ghostty Mist      another theme of bookokrat/config.yaml

Ghostty is driven with AppleScript, so macOS asks once whether the terminal may control it. If Ghostty runs already, the
script starts another one, and macOS sends the commands to the newest.

All open apps are hidden during this time and come back at the end. Leave the keyboard and the mouse alone: if
another window comes to the front, no picture is taken. The app that runs the script needs the permission for
screen recording.
"""
import glob
import os
import re
import subprocess
import sys
import tempfile
import time

HOME = os.environ['HOME']
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEMO = f'{REPO}/demo'
WALLPAPER = f'{REPO}/wallpaper/mandelbrot_set_7680x4320.png'
KITTY = '/Applications/kitty.app/Contents/MacOS/kitty'
BUILD = './build.sh --clean --bib'
GAP, TITLE = 24, 33  # points around the window, and the height of a title bar

# The window gets these variables only, and none of the program that runs the script.
ENV = {name: os.environ[name] for name in ('HOME', 'USER', 'TMPDIR')}
ENV.update(LOGNAME=ENV['USER'], SHELL='/bin/zsh', LANG='en_US.UTF-8',
           PATH=f'{HOME}/.local/bin:/opt/homebrew/bin:/Library/TeX/texbin:/usr/bin:/bin:/usr/sbin:/sbin')


def bookokrat_home(folder, theme):
    """A home folder for bookokrat alone, with the theme and without a reading position."""
    home = f'{folder}/{theme}'
    os.makedirs(f'{home}/.config/bookokrat')
    with open(f'{REPO}/bookokrat/config.yaml') as file:
        config = re.sub('^theme: .*', f'theme: "{theme}"', file.read(), flags=re.M)
    with open(f'{home}/.config/bookokrat/config.yaml', 'w') as file:
        file.write(config)
    return home


def kitty(desktop, number, area, theme, folder):
    x, y, width, height = area
    socket = f'{folder}/{theme}.sock'
    options = {'remember_window_size': 'no', 'initial_window_width': width - 2 * GAP,
               'initial_window_height': height - 2 * GAP - TITLE, 'enabled_layouts': 'splits', 'font_size': 12,
               'allow_remote_control': 'yes', 'inactive_text_alpha': 1, 'scrollbar': 'never', 'cursor_blink_interval': 0}
    line = [KITTY, '--position', f'{x + GAP}x{y + GAP + TITLE}', '--listen-on', f'unix:{socket}', '-d', DEMO, '--title', 'LaTeX']
    for name, value in options.items():
        line += ['-o', f'{name}={value}']
    line += ['micro', '-colorscheme', 'simple', '-softwrap', 'true', '-wordwrap', 'true', 'ringdown.tex']
    window = subprocess.Popen(line, env=ENV, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def control(*command, text=None):
        address = glob.glob(socket + '*')[0]  # Kitty appends its process number
        return subprocess.run([KITTY, '@', '--to', f'unix:{address}', *command], input=text, text=True, capture_output=True)

    try:
        time.sleep(1.5)
        home = bookokrat_home(folder, theme)
        control('launch', '--location=vsplit', '--bias=54', '--spacing=padding=0', '--cwd', DEMO,
                '--var', 'role=pdf', '/bin/zsh', '-c', 'sleep 90')
        control('focus-window', '--match', 'id:1')
        control('send-text', '--match', 'id:1', '--stdin', text='\x05goto 140\r')  # Ctrl+E: the command line of micro
        control('launch', '--location=hsplit', '--bias=42', '--cwd', DEMO, '--var', 'role=build', '/bin/zsh', '-il')
        time.sleep(1.5)
        control('send-text', '--match', 'var:role=build', '--stdin', text=f' clear; {BUILD}\r')
        for _ in range(40):
            time.sleep(0.5)
            if 'Output written' in control('get-text', '--match', 'var:role=build').stdout:
                break
        else:
            sys.exit('The build did not finish.')
        # The PDF of this build, in place of the empty split
        control('launch', '--type=overlay', '--match', 'var:role=pdf', '--next-to', 'var:role=pdf', '--spacing=padding=0',
                '--cwd', DEMO, '--env', f'HOME={home}', '--var', 'role=book',
                '/opt/homebrew/bin/bookokrat', '--zen-mode', f'{DEMO}/ringdown.pdf')
        time.sleep(3)
        control('send-text', '--match', 'var:role=book', '--stdin', text='l')  # the next page, with the figures
        time.sleep(2)
        for _ in range(8):
            control('focus-window', '--match', 'var:role=book')
            time.sleep(0.6)
            if capture(desktop, number, area, window.pid, f'{DEMO}/latex_kitty_{theme.lower()}.png'):
                return
        sys.exit('Another window is in front. No picture was taken.')
    finally:
        window.terminate()
        window.wait()


def ghostty(desktop, number, area, theme, folder):
    x, y, width, height = area
    home = bookokrat_home(folder, theme)
    program = f'{folder}/{theme}.sh'
    with open(program, 'w') as file:
        file.write(f'#!/bin/zsh\ncd {DEMO}\nprintf "\\e]2;LaTeX\\a"\nexport PATH={ENV["PATH"]}\n'
                   'exec micro -backup false -colorscheme simple -softwrap true -wordwrap true ringdown.tex +140:1\n')
    os.chmod(program, 0o755)
    # Ghostty takes its size in cells, here of the font size 12, and adds the padding twice.
    options = {'font-size': 12, 'window-width': int((width - 2 * GAP - 40) / 7), 'window-height': int((height - 2 * GAP - TITLE - 40) / 16),
               'window-position-x': GAP, 'window-position-y': GAP, 'window-save-state': 'never', 'title': 'LaTeX',
               'quit-after-last-window-closed': 'true', 'auto-update': 'off', 'scrollbar': 'never', 'unfocused-split-opacity': 1}
    line = ['open', '-na', 'Ghostty.app', '--args', *(f'--{name}={value}' for name, value in options.items()), '-e', program]
    subprocess.run(line, env=ENV, check=True)
    time.sleep(2)
    pid = subprocess.run(['pgrep', '-f', f'MacOS/ghostty .*{program}'], capture_output=True, text=True).stdout.split()[0]

    def ask(*lines):
        script = '\n'.join(('tell application "Ghostty"', *lines, 'end tell'))
        answer = subprocess.run(['osascript', '-e', script], capture_output=True, text=True, timeout=20)
        if answer.returncode:
            sys.exit(answer.stderr)
        return answer.stdout.strip()

    def split(pane, direction, command=''):
        return ask('set options to new surface configuration', f'set initial working directory of options to "{DEMO}"',
                   'set font size of options to 12', f'set command of options to "{command}"' if command else '',
                   f'return id of (split (terminal id "{pane}") direction {direction} with configuration options)')

    def act(pane, action):
        ask(f'perform action "{action}" on terminal id "{pane}"')

    try:
        source, done = ask('return id of terminal 1 of front window'), f'{folder}/{theme}.done'
        # The split of the PDF waits for this build. bookokrat gets a home folder of its own, so it leaves the real settings alone.
        reader = f'/opt/homebrew/bin/bookokrat --zen-mode {DEMO}/ringdown.pdf'
        book = split(source, 'right', f"/bin/sh -c 'until [ -e {done} ]; do sleep 0.2; done; HOME={home} exec {reader}'")
        act(source, f'resize_split:left,{int(0.04 * width)}')
        build = split(source, 'down')
        act(source, f'resize_split:down,{int(0.08 * height)}')
        time.sleep(1.5)
        ask(f'input text " clear; {BUILD}; touch {done}" to terminal id "{build}"', f'send key "enter" to terminal id "{build}"')
        for _ in range(60):
            time.sleep(0.5)
            if os.path.exists(done):
                break
        else:
            sys.exit('The build did not finish.')
        time.sleep(3)
        ask(f'send key "l" to terminal id "{book}"')  # the next page, with the figures
        time.sleep(2)
        for _ in range(8):
            ask(f'focus terminal id "{book}"')
            time.sleep(0.6)
            if capture(desktop, number, area, pid, f'{DEMO}/latex_ghostty_{theme.lower()}.png'):
                return
        sys.exit('Another window is in front. No picture was taken.')
    finally:
        os.kill(int(pid), 15)


def capture(desktop, number, area, pid, path):
    """Take the picture if only this window and the wallpaper are on the screen."""
    print(file=desktop.stdin, flush=True)
    if desktop.stdout.readline().split()[:2] != [str(pid), number]:
        return False
    subprocess.run(['screencapture', '-x', '-R', ','.join(map(str, area)), path], check=True)
    print(path)
    return True


if __name__ == '__main__':
    picture = {'kitty': kitty, 'ghostty': ghostty}.get(sys.argv[1] if sys.argv[1:] else '')
    if not picture:
        sys.exit(__doc__)
    desktop = subprocess.Popen(['swift', f'{REPO}/utils/desktop.swift', WALLPAPER], stdin=subprocess.PIPE,
                               stdout=subprocess.PIPE, text=True)
    with tempfile.TemporaryDirectory(dir='/tmp') as folder:  # a short path, because it holds a socket
        try:
            number, *area = desktop.stdout.readline().split() or sys.exit('The screen is locked.')
            for theme in sys.argv[2:] or ('Spacemacs', 'Snow'):
                picture(desktop, number, [int(value) for value in area], theme, folder)
        finally:
            desktop.stdin.close()
            desktop.wait()
