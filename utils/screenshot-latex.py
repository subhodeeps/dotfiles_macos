#!/usr/bin/env python3
"""Take the pictures of the LaTeX setup: micro, the build and the PDF in bookokrat, in three splits of one Kitty window.

    utils/screenshot-latex.py              demo/latex_spacemacs.png and demo/latex_snow.png, about 40 seconds
    utils/screenshot-latex.py Mist         another theme of bookokrat/config.yaml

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


def picture(desktop, number, area, theme, folder):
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
            print(file=desktop.stdin, flush=True)
            if desktop.stdout.readline().split()[:2] == [str(window.pid), number]:
                path = f'{DEMO}/latex_{theme.lower()}.png'
                subprocess.run(['screencapture', '-x', '-R', ','.join(map(str, area)), path], check=True)
                print(path)
                return
        sys.exit('Another window is in front. No picture was taken.')
    finally:
        window.terminate()
        window.wait()


if __name__ == '__main__':
    if '-h' in sys.argv or '--help' in sys.argv:
        sys.exit(__doc__)
    desktop = subprocess.Popen(['swift', f'{REPO}/utils/desktop.swift', WALLPAPER], stdin=subprocess.PIPE,
                               stdout=subprocess.PIPE, text=True)
    with tempfile.TemporaryDirectory(dir='/tmp') as folder:  # a short path, because it holds a socket
        try:
            number, *area = desktop.stdout.readline().split() or sys.exit('The screen is locked.')
            for theme in sys.argv[1:] or ('Spacemacs', 'Snow'):
                picture(desktop, number, [int(value) for value in area], theme, folder)
        finally:
            desktop.stdin.close()
            desktop.wait()
