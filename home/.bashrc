# .bashrc
if test -n "$KITTY_INSTALLATION_DIR"; then
    export KITTY_SHELL_INTEGRATION="enabled"
    source "$KITTY_INSTALLATION_DIR/shell-integration/bash/kitty.bash"
fi

# Integrasi khusus agar Bash lancar di terminal editor Zed
if [ "$TERM_PROGRAM" = "zed" ]; then
    shopt -s checkwinsize
fi


# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

export PATH=$PATH:$HOME/.spicetify
# fastfetch

command -v oh-my-posh >/dev/null && eval "$(oh-my-posh init bash --config ~/.mytheme.omp.json)"

# Memaksa Bash memperbarui ukuran baris setelah window di-resize
shopt -s checkwinsize

# >>> OMP project detection >>>
set_poshcontext() {
    local context project_type project_version
    local dir found_docker docker_output file

    context="$("$HOME/.local/bin/posh-framework-context" "$PWD" 2>/dev/null || printf '|')"
    IFS='|' read -r project_type project_version <<< "$context"

    export POSH_PROJECT_TYPE="$project_type"
    export POSH_PROJECT_VERSION="$project_version"

    export POSH_DOCKER_PROJECT=""
    export POSH_DOCKER_VERSION=""

    dir="$PWD"
    found_docker=""

    while :; do
        for file in \
            "$dir/Dockerfile" \
            "$dir/Containerfile" \
            "$dir/compose.yaml" \
            "$dir/compose.yml" \
            "$dir/docker-compose.yaml" \
            "$dir/docker-compose.yml" \
            "$dir/.devcontainer/devcontainer.json"
        do
            if [[ -f "$file" ]]; then
                found_docker="yes"
                break
            fi
        done

        if [[ -z "$found_docker" ]] &&
           { compgen -G "$dir/Dockerfile.*" >/dev/null 2>&1 ||
             compgen -G "$dir/Containerfile.*" >/dev/null 2>&1; }; then
            found_docker="yes"
        fi

        [[ -n "$found_docker" || "$dir" == "/" ]] && break
        dir="${dir%/*}"
        [[ -n "$dir" ]] || dir="/"
    done

    if [[ -n "$found_docker" ]] && command -v docker >/dev/null 2>&1; then
        if [[ ! ${_POSH_DOCKER_CLI_VERSION+x} ]]; then
            docker_output="$(docker --version 2>/dev/null || true)"

            if [[ "$docker_output" =~ Docker[[:space:]]version[[:space:]]+([^,[:space:]]+) ]]; then
                _POSH_DOCKER_CLI_VERSION="${BASH_REMATCH[1]}"
            else
                _POSH_DOCKER_CLI_VERSION=""
            fi
        fi

        if [[ -n "$_POSH_DOCKER_CLI_VERSION" ]]; then
            export POSH_DOCKER_PROJECT="1"
            export POSH_DOCKER_VERSION="$_POSH_DOCKER_CLI_VERSION"
        fi
    fi
}
# <<< OMP project detection <<<

# Sumber warna Matugen untuk lyricsooo
export LYRICSOOO_COLOR_SOURCE=matugen

# Sinkronkan warna cmatrix ke palet Matugen (live via OSC 4 / reset OSC 104)
cmatrix() {
    local custom=0 arg c1="" c2="" tty_dev="" tty_short="" marker=""
    local state_dir="$HOME/.cache/skwd-live"
    for arg in "$@"; do
        case "$arg" in
            -C|-C*|-r|-h|-V|-[!-]*C*|-[!-]*r*) custom=1 ;;
        esac
    done
    if [ "$custom" -eq 0 ] && [ -t 1 ] && [ -s "$HOME/.cache/matugen/cmatrix.colors" ]; then
        {
            IFS= read -r c1 || true
            IFS= read -r c2 || true
        } < "$HOME/.cache/matugen/cmatrix.colors"
        c1=$(printf '%s' "$c1" | tr -d '#[:space:]' | tr 'a-f' 'A-F')
        c2=$(printf '%s' "$c2" | tr -d '#[:space:]' | tr 'a-f' 'A-F')
        if [[ "$c1" =~ ^[0-9A-F]{6}$ && "$c2" =~ ^[0-9A-F]{6}$ ]]; then
            tty_dev=$(tty 2>/dev/null || true)
            if [ -c "$tty_dev" ]; then
                mkdir -p "$state_dir"
                tty_short="${tty_dev#/dev/}"
                marker="$state_dir/live-${tty_short//\//-}"
            fi
            (
                if [ -n "$marker" ]; then
                    printf '%s\n%s\n' "cmatrix" "$tty_dev" > "$marker"
                    trap 'rm -f "$marker"; printf "\033]104;5\007\033]104;13\007"' EXIT INT TERM
                else
                    trap 'printf "\033]104;5\007\033]104;13\007"' EXIT INT TERM
                fi
                printf '\033]4;5;rgb:%s/%s/%s\007\033]4;13;rgb:%s/%s/%s\007' \
                    "${c1:0:2}" "${c1:2:2}" "${c1:4:2}" \
                    "${c2:0:2}" "${c2:2:2}" "${c2:4:2}"
                command cmatrix -C magenta "$@"
            )
            return $?
        fi
    fi
    command cmatrix "$@"
}

# Auto-reload peaclock saat wallpaper berganti (baca ulang ~/.peaclock/config)
peaclock() {
    local state_dir="$HOME/.cache/skwd-live"
    local rev_file="$state_dir/rev"
    local tty_dev="" tty_short="" marker="" prev_rev="" cur_rev=""
    if [ ! -t 0 ] || [ ! -t 1 ]; then
        command peaclock "$@"
        return
    fi
    tty_dev=$(tty 2>/dev/null || true)
    if [ ! -c "$tty_dev" ]; then
        command peaclock "$@"
        return
    fi
    mkdir -p "$state_dir"
    tty_short="${tty_dev#/dev/}"
    marker="$state_dir/live-${tty_short//\//-}"
    (
        trap 'rm -f "$marker"' EXIT
        trap 'exit 130' INT
        trap 'exit 143' TERM
        printf '%s\n%s\n' "peaclock" "$tty_dev" > "$marker"
        while true; do
            prev_rev=$(cat "$rev_file" 2>/dev/null || true)
            command peaclock "$@"
            cur_rev=$(cat "$rev_file" 2>/dev/null || true)
            [ "$cur_rev" != "$prev_rev" ] || break
        done
    )
}

# Sinkronkan warna pipes.sh ke palet Matugen + auto-reload (PID + flag)
pipes.sh() {
    local custom=0 arg hex direct_term="xterm-direct"
    local -a args=()
    for arg in "$@"; do
        case "$arg" in
            -c|-c*|-C|-h|-v) custom=1 ;;
        esac
    done
    if [ "$custom" -eq 1 ] || [ ! -t 0 ] || [ ! -t 1 ]; then
        command pipes.sh "$@"
        return
    fi
    case "${TERM:-}" in
        konsole*) infocmp konsole-direct >/dev/null 2>&1 && direct_term="konsole-direct" ;;
    esac
    if ! infocmp "$direct_term" >/dev/null 2>&1; then
        infocmp xterm-direct >/dev/null 2>&1 && direct_term="xterm-direct" || direct_term=""
    fi
    local state_dir="$HOME/.cache/skwd-live"
    local tty_dev="" tty_short="" marker="" reload_flag="" wpid=""
    tty_dev=$(tty 2>/dev/null || true)
    if [ ! -c "$tty_dev" ]; then
        command pipes.sh "$@"
        return
    fi
    mkdir -p "$state_dir"
    tty_short="${tty_dev#/dev/}"
    marker="$state_dir/live-${tty_short//\//-}"
    reload_flag="$state_dir/reload-${tty_short//\//-}"
    (
        trap 'rm -f "$marker" "$reload_flag"' EXIT
        trap 'exit 130' INT
        trap 'exit 143' TERM
        wpid="${BASHPID:-$(sh -c 'echo $PPID')}"
        printf '%s\n%s\n%s\n' "pipes.sh" "$tty_dev" "$wpid" > "$marker"
        while true; do
            rm -f "$reload_flag"
            args=()
            if [ -n "$direct_term" ] && [ -s "$HOME/.cache/matugen/pipes.colors" ]; then
                while IFS= read -r hex || [ -n "$hex" ]; do
                    case "$hex" in
                        "#"[0-9a-fA-F]*) args+=(-c "$hex") ;;
                    esac
                done < "$HOME/.cache/matugen/pipes.colors"
            fi
            if [ "${#args[@]}" -gt 0 ]; then
                TERM="$direct_term" command pipes.sh "${args[@]}" "$@"
            else
                command pipes.sh "$@"
            fi
            [ -f "$reload_flag" ] || break
        done
    )
}

# Sinkronkan warna lavat ke palet Matugen + auto-reload saat ganti wallpaper
lavat() {
    local custom=0 arg c1="" c2=""
    local -a pass=()
    for arg in "$@"; do
        case "$arg" in
            -c|-c*|-k|-k*|-p|-p*|-h) custom=1 ;;
            -g) continue ;;
        esac
        pass+=("$arg")
    done
    if [ "$custom" -eq 1 ] || [ ! -t 0 ] || [ ! -t 1 ]; then
        command lavat "$@"
        return
    fi
    local state_dir="$HOME/.cache/skwd-live"
    local rev_file="$state_dir/rev"
    local tty_dev="" tty_short="" marker="" prev_rev="" cur_rev=""
    tty_dev=$(tty 2>/dev/null || true)
    if [ ! -c "$tty_dev" ]; then
        command lavat "$@"
        return
    fi
    mkdir -p "$state_dir"
    tty_short="${tty_dev#/dev/}"
    marker="$state_dir/live-${tty_short//\//-}"
    (
        trap 'rm -f "$marker"' EXIT
        trap 'exit 130' INT
        trap 'exit 143' TERM
        printf '%s\n%s\n' "lavat" "$tty_dev" > "$marker"
        while true; do
            prev_rev=$(cat "$rev_file" 2>/dev/null || true)
            c1=""; c2=""
            if [ -s "$HOME/.cache/matugen/lavat.colors" ]; then
                {
                    IFS= read -r c1 || true
                    IFS= read -r c2 || true
                } < "$HOME/.cache/matugen/lavat.colors"
                c1=$(printf '%s' "$c1" | tr -d '#[:space:]' | tr 'a-f' 'A-F')
                c2=$(printf '%s' "$c2" | tr -d '#[:space:]' | tr 'a-f' 'A-F')
            fi
            if [[ "$c1" =~ ^[0-9A-F]{6}$ && "$c2" =~ ^[0-9A-F]{6}$ ]]; then
                command lavat -g -c "$c1" -k "$c2" "${pass[@]}"
            else
                command lavat "$@"
            fi
            cur_rev=$(cat "$rev_file" 2>/dev/null || true)
            [ "$cur_rev" != "$prev_rev" ] || break
        done
    )
}

# opencode
export PATH=$HOME/.opencode/bin:$PATH

# Sinkronkan warna aksen drift ke palet Matugen (live via OSC 4 / reset OSC 104)
drift() {
    local skip=0 arg c1="" c2="" tty_dev="" tty_short="" marker=""
    local state_dir="$HOME/.cache/skwd-live"
    for arg in "$@"; do
        case "$arg" in
            --) break ;;
            --check|--lastfm-login|--lastfm-logout|--completions|--completions=*|-h|--help|-V|--version) skip=1 ;;
        esac
    done
    if [ "$skip" -eq 0 ] && [ -t 1 ] && [ -s "$HOME/.cache/matugen/cmatrix.colors" ]; then
        {
            IFS= read -r c1 || true
            IFS= read -r c2 || true
        } < "$HOME/.cache/matugen/cmatrix.colors"
        c1=$(printf '%s' "$c1" | tr -d '#[:space:]' | tr 'a-f' 'A-F')
        c2=$(printf '%s' "$c2" | tr -d '#[:space:]' | tr 'a-f' 'A-F')
        if [[ "$c1" =~ ^[0-9A-F]{6}$ && "$c2" =~ ^[0-9A-F]{6}$ ]]; then
            tty_dev=$(tty 2>/dev/null || true)
            if [ -c "$tty_dev" ]; then
                mkdir -p "$state_dir"
                tty_short="${tty_dev#/dev/}"
                marker="$state_dir/live-${tty_short//\//-}"
            fi
            (
                if [ -n "$marker" ]; then
                    printf '%s\n%s\n' "drift" "$tty_dev" > "$marker"
                    trap 'rm -f "$marker"; printf "\033]104;5\007\033]104;13\007"' EXIT INT TERM
                else
                    trap 'printf "\033]104;5\007\033]104;13\007"' EXIT INT TERM
                fi
                printf '\033]4;5;rgb:%s/%s/%s\007\033]4;13;rgb:%s/%s/%s\007' \
                    "${c1:0:2}" "${c1:2:2}" "${c1:4:2}" \
                    "${c2:0:2}" "${c2:2:2}" "${c2:4:2}"
                command drift "$@"
            )
            return $?
        fi
    fi
    command drift "$@"
}
