------------------------------------------------------------
-- MY BINDS
------------------------------------------------------------

hl.bind(
    mainMod .. " + Return",
    hl.dsp.exec_cmd(terminal)
)

hl.bind(
    "SUPER + F1",
    hl.dsp.exec_cmd("noctalia msg panel-toggle kenn/keybind-cheatsheet:cheatsheet")
)

hl.bind(
    "SUPER + CTRL + B",
    hl.dsp.exec_cmd(browser)
)

hl.bind("SUPER + CTRL + A", hl.dsp.submap("AppImages"))
hl.define_submap("AppImages", "reset", function()
    hl.bind("L", hl.dsp.exec_cmd("/Files/Computers/Appimages/LocalSend.AppImage"))
    hl.bind("P", hl.dsp.exec_cmd("/Files/Computers/Appimages/pdfcraft.AppImage"))

end)

hl.bind("SUPER + CTRL + F", hl.dsp.submap("files"))
hl.define_submap("files", "reset", function()
    hl.bind("A", hl.dsp.exec_cmd("xdg-open /Files/AI/"))
    hl.bind("B", hl.dsp.exec_cmd("xdg-open /run/media/drew/36f83a0d-7333-4cde-ae64-b339e202cbd1"))
    hl.bind("C", hl.dsp.exec_cmd("xdg-open /Files/Computers/"))
    hl.bind("D", hl.dsp.exec_cmd("xdg-open /Files/Documents/"))
    hl.bind("G", hl.dsp.exec_cmd("xdg-open /Files/Games/"))
    hl.bind("H", hl.dsp.exec_cmd("xdg-open /home/drew/"))
    hl.bind("P", hl.dsp.exec_cmd("xdg-open /Files/Pictures/"))
    
end)

hl.bind("SUPER + CTRL + G", hl.dsp.submap("games"))
hl.define_submap("games", "reset", function()
    hl.bind("D", hl.dsp.exec_cmd("lutris lutris:rungameid/1"))
    hl.bind("L", hl.dsp.exec_cmd("lutris"))
    hl.bind("P", hl.dsp.exec_cmd("lutris lutris:rungameid/12"))
    hl.bind("S", hl.dsp.exec_cmd("steam"))
    hl.bind("G", hl.dsp.exec_cmd("lutris lutris:rungameid/13"))
    hl.bind("2", hl.dsp.exec_cmd("lutris lutris:rungameid/15"))
    
end)

hl.bind(
    "SUPER + CTRL + L",
    hl.dsp.exec_cmd("/Files/Computers/Appimages/LocalSend.AppImage")
)


hl.bind("SUPER + CTRL + M", hl.dsp.submap("ollama"))
hl.define_submap("ollama", "reset", function()
    -- Service management
    hl.bind("S", hl.dsp.exec_cmd("systemctl --user start ollama"))
    hl.bind("X", hl.dsp.exec_cmd("systemctl --user stop ollama"))
    hl.bind("R", hl.dsp.exec_cmd("systemctl --user restart ollama"))
    -- Model management
    hl.bind("8", hl.dsp.exec_cmd(terminal .. " -e ollama run qwen3:8b --think=false"))
    hl.bind("9", hl.dsp.exec_cmd(terminal .. " -e ollama run qwen3.5:9b --think=false"))
    hl.bind("0", hl.dsp.exec_cmd(terminal .. " -e ollama run gemma4:12b --think=false"))
    
end)

hl.bind(
    "SUPER + CTRL + P",
    hl.dsp.exec_cmd("/Files/Computers/Appimages/pdfcraft.AppImage")
)

hl.bind("SUPER + CTRL + R", hl.dsp.submap("rofi"))
hl.define_submap("rofi", "reset", function()
    hl.bind("A", hl.dsp.exec_cmd("~/.local/bin/rofi-audio.sh"))
    hl.bind("E", hl.dsp.exec_cmd("~/.local/bin/rofi-beats.sh"))
    hl.bind("M", hl.dsp.exec_cmd("~/.local/bin/rofi-mixer.sh"))
    hl.bind("N", hl.dsp.exec_cmd("~/.local/bin/rofi-wifi-menu.sh"))
    hl.bind("V", hl.dsp.exec_cmd("~/.local/bin/rofi-vpn.sh"))

end)

hl.bind("SUPER + CTRL + T", hl.dsp.submap("terminal"))
hl.define_submap("terminal", "reset", function()
    hl.bind("B", hl.dsp.exec_cmd(terminal .. " -e btop"))
    hl.bind("T", hl.dsp.exec_cmd(terminal .. " -e tmux"))
    hl.bind("V", hl.dsp.exec_cmd(terminal .. " -e nvim"))
    
end)
