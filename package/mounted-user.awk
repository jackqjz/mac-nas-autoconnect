# Read macOS mount -t smbfs output. Only trust the current user's mounts.
BEGIN {
    suffix = "@" target
    owner_suffix = ", mounted by " owner ")"
}
$2 == "on" && substr($0, length($0) - length(owner_suffix) + 1) == owner_suffix {
    if (substr($1, 1, 2) != "//") next
    source = substr($1, 3)
    if (source == target) {
        uncertain = 1
        next
    }
    start = length(source) - length(suffix) + 1
    if (start < 1 || substr(source, start) != suffix) next
    user = substr(source, 1, start - 1)
    if (user !~ /^[A-Za-z0-9_.-]+$/ || length(user) > 32 || tolower(user) == "guest") uncertain = 1
    if (candidate != "" && candidate != user) uncertain = 1
    candidate = user
}
END {
    if (uncertain || candidate == "") exit 1
    print candidate
}
