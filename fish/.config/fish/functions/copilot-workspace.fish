function copilot-workspace
    set -l workspace (realpath $argv[1])
    set -l base (dirname "$workspace")
    set -l args

    for folder in (jq -r '.folders[].path' "$workspace")
        if string match -q '/*' "$folder"
            set -a args --add-dir "$folder"
        else
            set -a args --add-dir "$base/$folder"
        end
    end

    copilot -C "$base" $args $argv[2..-1]
end
