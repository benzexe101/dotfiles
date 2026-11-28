function python-start --wraps='toggl time-entries start --project-id 5295024 --description'
    set -l description "Python study"
    if set -q argv[1]
        set description (string join ' ' -- $argv)
    end
    toggl time-entries start --project-id 5295024 --description "$description"
end
