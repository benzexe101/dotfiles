# ~/.config/fish/functions/ka.fish 
function ka
    set cfg ~/.config/caelestia/shell.json
    set pidfile /tmp/keep_awake.pid
    if test -f $pidfile
        # Restore original timeout
        sed -i 's/"timeout": 999999/"timeout": 180/' $cfg
        rm $pidfile
        caelestia shell restart
        notify-send "Keep Awake" "Disabled"
    else
        # Set lock timeout to huge value
        sed -i 's/"timeout": 180/"timeout": 999999/' $cfg
        touch $pidfile
        caelestia shell restart
        notify-send "Keep Awake" "Enabled"
    end
end
