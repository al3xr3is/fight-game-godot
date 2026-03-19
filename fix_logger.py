import os

def replace_in_file(path):
    with open(path, 'r') as f:
        content = f.read()
    content = content.replace('const Logger =', 'const SGLogger =')
    content = content.replace('Logger.', 'SGLogger.')
    with open(path, 'w') as f:
        f.write(content)

files = [
    r"c:\godot\fight-game-godot\addons\godot-rollback-netcode\SyncReplay.gd",
    r"c:\godot\fight-game-godot\addons\godot-rollback-netcode\SyncManager.gd",
    r"c:\godot\fight-game-godot\addons\godot-rollback-netcode\log_inspector\LogData.gd",
    r"c:\godot\fight-game-godot\addons\godot-rollback-netcode\log_inspector\FrameViewer.gd",
    r"c:\godot\fight-game-godot\addons\godot-rollback-netcode\log_inspector\FrameDataGrid.gd",
    r"c:\godot\fight-game-godot\addons\godot-rollback-netcode\log_inspector\FrameDataGraphCanvas.gd"
]

for p in files:
    if os.path.exists(p):
        replace_in_file(p)
    else:
        print("Missing:", p)
