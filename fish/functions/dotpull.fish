function dotpull --description "Safely update dotfiles from GitHub"
    set -l repo "$HOME/dev/dotfiles"

    set -l changes (git -C "$repo" status --porcelain)
    or return 1

    if test (count $changes) -gt 0
        echo "Local changes detected."
        echo "Commit or review your changes before pulling."
        return 1
    end

    echo "Retrieving dotfile updates..."

    git -C "$repo" pull --ff-only; or return 1

    echo
    echo "Checking configuration integrity..."

    "$repo/bin/dotdoctor"
end
