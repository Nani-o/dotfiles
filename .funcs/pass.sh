# Browse password-store entries and choose an action.
function p {
    local dependency store entry action
    local -a entries

    for dependency in pass fzf; do
        if ! command -v "$dependency" >/dev/null 2>&1; then
            printf 'p: required command not found: %s\n' "$dependency" >&2
            return 1
        fi
    done

    store="${PASSWORD_STORE_DIR:-$HOME/.password-store}"
    store="${store%/}"
    entries=("$store"/**/*.gpg(ND-.))
    if (( ${#entries} == 0 )); then
        printf 'p: no password-store entries found in %s\n' "$store" >&2
        return 1
    fi
    entries=("${entries[@]#"$store"/}")
    entries=("${entries[@]%.gpg}")

    entry="$(printf '%s\n' "${entries[@]}" |
        fzf --layout=reverse --no-multi --prompt='Password: ')" || return 0
    [[ -n "$entry" ]] || return 0

    action="$(printf '%s\n' copy show edit cancel |
        fzf --layout=reverse --no-multi --prompt='Action: ' --header="$entry")" || return 0

    case "$action" in
        copy) pass show --clip -- "$entry" ;;
        show) pass show -- "$entry" ;;
        edit) pass edit -- "$entry" ;;
        cancel|'') return 0 ;;
    esac
}
