function md --description "Open markdown files in a Herdr preview pane"
    if test (count $argv) -eq 0
        echo "usage: md FILE.md..." >&2
        return 2
    end
    for f in $argv
        set -l abs (path resolve -- $f)
        if not test -f $abs
            echo "md: not a file: $f" >&2
            return 1
        end
        set -l json (string replace -a '\\' '\\\\' -- $abs | string replace -a '"' '\\"')
        herdr-app do pane.split --direction right --mod markdown --props "{\"file\":\"$json\"}" >/dev/null
    end
end
