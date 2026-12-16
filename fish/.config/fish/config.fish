source /usr/share/cachyos-fish-config/cachyos-config.fish

function update_logo
  echo "Update Logo Successfully!"
end

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# starship config 
if status is-interactive
  starship init fish | source
end


# Added by Antigravity CLI installer
set -gx PATH "/home/derilkarf/.local/bin" $PATH
