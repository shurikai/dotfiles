# Everforest Dark file colors
# ANSI 24-bit RGB foreground values

() {
    local fg="38;2;211;198;170"
    local red="38;2;230;126;128"
    local orange="38;2;230;152;117"
    local yellow="38;2;219;188;127"
    local green="38;2;167;192;128"
    local aqua="38;2;131;192;146"
    local blue="38;2;127;187;179"
    local purple="38;2;214;153;182"
    local grey="38;2;133;146;137"

    local -a colors=(
        # File types
        "no=$fg"
        "fi=$fg"
        "di=1;$blue"
        "ln=$aqua"
        "or=1;$red"
        "mi=$red"
        "ex=1;$green"
        "pi=$yellow"
        "so=$purple"
        "bd=$orange"
        "cd=$orange"
        "do=$purple"

        # Special permissions
        "su=1;$red"
        "sg=1;$orange"
        "tw=1;$yellow"
        "ow=$yellow"
        "st=$blue"

        # Archives
        "*.tar=$orange"
        "*.gz=$orange"
        "*.bz2=$orange"
        "*.xz=$orange"
        "*.zst=$orange"
        "*.zip=$orange"
        "*.7z=$orange"
        "*.rar=$orange"
        "*.tgz=$orange"
        "*.jar=$orange"

        # Images
        "*.png=$purple"
        "*.jpg=$purple"
        "*.jpeg=$purple"
        "*.gif=$purple"
        "*.svg=$purple"
        "*.webp=$purple"
        "*.ico=$purple"
        "*.heic=$purple"

        # Audio and video
        "*.mp3=$purple"
        "*.flac=$purple"
        "*.wav=$purple"
        "*.ogg=$purple"
        "*.m4a=$purple"
        "*.mp4=$purple"
        "*.mkv=$purple"
        "*.mov=$purple"
        "*.webm=$purple"

        # Documents
        "*.md=$yellow"
        "*.txt=$yellow"
        "*.pdf=$yellow"
        "*.rst=$yellow"

        # Configuration and structured data
        "*.json=$yellow"
        "*.yaml=$yellow"
        "*.yml=$yellow"
        "*.toml=$yellow"
        "*.ini=$yellow"
        "*.conf=$yellow"
        "*.xml=$yellow"
        "*.csv=$yellow"

        # Temporary and generated files
        "*.log=$grey"
        "*.tmp=$grey"
        "*.bak=$grey"
        "*.swp=$grey"
        "*.old=$grey"
        "*.pyc=$grey"
        "*.o=$grey"
        "*.class=$grey"
        "*~=$grey"
    )

    export LS_COLORS="${(j.:.)colors}"
}

