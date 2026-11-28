function dotsync --description "Commit and push dotfile changes"
    set -l repo "$HOME/dev/dotfiles"

    if test (count $argv) -eq 0
        echo 'Usage: dotsync "Commit message"'
        return 1
    end

    git -C "$repo" status --short
    git -C "$repo" add -u; or return 1
    git -C "$repo" diff --cached --stat

    if git -C "$repo" diff --cached --quiet
        echo "No changes to commit."
        return 0
    end

    read -l -P "Commit and push these changes? [y/N] " confirm

    if test "$confirm" != y
        return 0
    end

    git -C "$repo" commit -m "$argv"; or return 1
    git -C "$repo" push
end
