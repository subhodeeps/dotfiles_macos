#!/usr/bin/env python3
"""Take the pictures of the README on a clean desktop.

    utils/screenshot.py main                  screenshot/screenshot.png, about 35 seconds
    utils/screenshot.py latex CONVERSATION    screenshot/latex.png, about 15 seconds

CONVERSATION is the ID of a Claude Code conversation in this folder. All open apps are hidden during this time
and come back at the end. Leave the keyboard and the mouse alone: if another window comes to the front, no
picture is taken. The app that runs the script needs the permission for screen recording.
"""
import glob
import os
import subprocess
import sys
import tempfile
import time

UTILS = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(UTILS)
HOME = os.environ['HOME']
WALLPAPER = f'{REPO}/wallpaper/mandelbrot_set_7680x4320.png'
KITTY = '/Applications/kitty.app/Contents/MacOS/kitty'
PURRTEX = f'{HOME}/.local/bin/purrtex'
GAP, TITLE = 10, 33  # points between the windows, and the height of a title bar

# The windows get these variables only, and none of the program that runs the script.
ENV = {name: os.environ[name] for name in ('HOME', 'USER', 'TMPDIR')}
ENV.update(LOGNAME=ENV['USER'], SHELL='/bin/zsh', LANG='en_US.UTF-8',
           PATH=f'{HOME}/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin')

windows = []


class Window:
    """A Kitty window, placed and sized in points, title bar included."""

    def __init__(self, x, y, width, height, *command, title=None, folder=REPO):
        self.socket = f'{sockets}/{len(windows)}'
        options = {'remember_window_size': 'no', 'initial_window_width': width, 'initial_window_height': height - TITLE,
                   'font_size': 11, 'allow_remote_control': 'yes', 'inactive_text_alpha': 1, 'scrollbar': 'never'}
        line = [KITTY, '--position', f'{x}x{y + TITLE}', '--listen-on', f'unix:{self.socket}', '-d', folder]
        for name, value in options.items():
            line += ['-o', f'{name}={value}']
        if title:
            line += ['--title', title]
        self.process = subprocess.Popen(line + list(command), env=ENV, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        windows.append(self)
        time.sleep(0.8)

    def control(self, *command, text=None):
        socket = glob.glob(self.socket + '*')[0]  # Kitty appends its process number
        subprocess.run([KITTY, '@', '--to', f'unix:{socket}', *command], input=text, text=True, capture_output=True)

    def enter(self, line, wait=1.0):
        self.control('send-text', '--stdin', text=f' {line}\r')  # the space keeps the line out of the history
        time.sleep(wait)


def output(command):
    """Run a command and keep its output in the window, without a prompt or a cursor."""
    return '/bin/sh', '-c', f'sleep 1; {command}; printf "\\033[?25l"; exec sleep 60'


def main_picture(x, y, width, height):
    w, h, upper = (width - 3 * GAP) // 2, (height - 3 * GAP) // 2, 618
    left, right = x + GAP, x + 2 * GAP + w
    Window(right, y + 2 * GAP + h, w, h, '/opt/homebrew/bin/mactop', title='mactop')
    julia = Window(right, y + GAP, w, h, folder=f'{REPO}/demo')
    plot = output(f'{os.path.dirname(KITTY)}/kitten icat --place 100x19@2x0 --scale-up demo/bifurcation.png')
    Window(left, y + 2 * GAP + upper, w, height - 3 * GAP - upper, *plot, title='kitten icat demo/bifurcation.png')
    shell = Window(left, y + GAP, w, upper)
    time.sleep(2)
    julia.enter('clear', 0.4)
    julia.enter('bat -r 58:68 bifurcation_metal.jl', 0.6)
    julia.enter('julia -t auto --project=. bifurcation_metal.jl 30', 0.2)
    shell.enter('lsd -l')
    time.sleep(18)  # until mactop shows the load


def latex_picture(x, y, width, height, conversation):
    w, upper = (width - 3 * GAP) // 2, (height - 3 * GAP) // 2 + 90
    left, right = x + GAP, x + 2 * GAP + w
    note = Window(right, y + GAP, w, upper, *output(f'{PURRTEX} demo/logistic.md'), title='purrtex demo/logistic.md')
    prompt = Window(right, y + 2 * GAP + upper, w, height - 3 * GAP - upper)
    Window(left, y + GAP, w, height - 2 * GAP, PURRTEX, 'claude', '--resume', conversation, title='purrtex claude')
    time.sleep(2)
    prompt.enter('clear', 0.5)
    prompt.enter(r'$$i\hbar\,\partial_t \psi = \left( -\frac{\hbar^2}{2m} \nabla^2 + V \right) \psi$$')
    prompt.enter(r'$G_{\mu\nu} + \Lambda g_{\mu\nu} = 8\pi G\, T_{\mu\nu} / c^4$')
    note.control('scroll-window', 'start')


def capture(desktop, number, area, path):
    """Take the picture when only the windows of this script and the wallpaper are in front."""
    ours = {str(window.process.pid) for window in windows}
    for _ in range(8):
        for window in windows:  # the last one keeps the focus
            window.control('focus-window')
            time.sleep(0.2)
        time.sleep(0.4)
        print(file=desktop.stdin, flush=True)
        order = desktop.stdout.readline().split()
        if set(order[:len(ours)]) == ours and order[len(ours)] == number:
            subprocess.run(['screencapture', '-x', '-R', ','.join(map(str, area)), path], check=True)
            return
    sys.exit('Another window is in front. No picture was taken.')


if __name__ == '__main__':
    which, *conversation = sys.argv[1:] or ['help']
    if (which, len(conversation)) not in (('main', 0), ('latex', 1)):
        sys.exit(__doc__)
    desktop = subprocess.Popen(['swift', f'{UTILS}/desktop.swift', WALLPAPER], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    with tempfile.TemporaryDirectory() as sockets:
        try:
            number, *area = desktop.stdout.readline().split() or sys.exit('The screen is locked.')
            area = [int(value) for value in area]
            if which == 'main':
                main_picture(*area)
                capture(desktop, number, area, f'{REPO}/screenshot/screenshot.png')
            else:
                latex_picture(*area, *conversation)
                capture(desktop, number, area, f'{REPO}/screenshot/latex.png')
                claude = windows[-1]  # quit it properly, because Claude Code counts a killed start as a failure
                claude.control('send-text', '/exit')
                time.sleep(0.3)
                claude.control('send-text', r'\r')
                time.sleep(1.2)
        finally:
            for window in windows:
                window.process.terminate()
            desktop.stdin.close()
            desktop.wait()
