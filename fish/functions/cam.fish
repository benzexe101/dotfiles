function cam
    set PASS "_l0PbKlyQTWWTvRRfiZvCw"
    set PANEL "192.168.68.50:8554"

    switch $argv[1]
        case doorbell
            nohup mpv rtsp://user:$PASS@$PANEL/Video-28_SD > /dev/null 2>&1 &
            disown
            echo "Streaming Doorbell..."
        case front
            nohup mpv rtsp://user:$PASS@$PANEL/Video-34_SD > /dev/null 2>&1 &
            disown
            echo "Streaming Front Yard..."
        case back
            nohup mpv rtsp://user:$PASS@$PANEL/Video-35_SD > /dev/null 2>&1 &
            disown
            echo "Streaming Backyard..."
        case living
            nohup mpv rtsp://user:$PASS@$PANEL/Video-56_SD > /dev/null 2>&1 &
            disown
            echo "Streaming Living Room..."
        case hd
            # HD versions — more CPU but higher quality
            switch $argv[2]
                case doorbell
                    nohup mpv rtsp://user:$PASS@$PANEL/Video-28 > /dev/null 2>&1 &
                case front
                    nohup mpv rtsp://user:$PASS@$PANEL/Video-34 > /dev/null 2>&1 &
                case back
                    nohup mpv rtsp://user:$PASS@$PANEL/Video-35 > /dev/null 2>&1 &
                case living
                    nohup mpv rtsp://user:$PASS@$PANEL/Video-56 > /dev/null 2>&1 &
                case '*'
                    echo "Usage: cam hd [doorbell|front|back|living]"
                    return 1
            end
            disown
            echo "Streaming $argv[2] in HD..."
        case all
            nohup mpv rtsp://user:$PASS@$PANEL/Video-28_SD > /dev/null 2>&1 &
            disown
            nohup mpv rtsp://user:$PASS@$PANEL/Video-34_SD > /dev/null 2>&1 &
            disown
            nohup mpv rtsp://user:$PASS@$PANEL/Video-35_SD > /dev/null 2>&1 &
            disown
            nohup mpv rtsp://user:$PASS@$PANEL/Video-56_SD > /dev/null 2>&1 &
            disown
            echo "Streaming all cameras..."
        case stop
            pkill -f "rtsp://user"
            echo "Stopped all streams."
        case '*'
            echo "Usage: cam [doorbell|front|back|living|all|stop]"
            echo "       cam hd [doorbell|front|back|living]"
    end
end
