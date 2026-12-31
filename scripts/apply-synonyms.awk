# terminology の禁止表記を散文へ置き換える。
# 検査側（find-synonyms.awk / prose-lines.awk）と同じ範囲・同じ一致規則:
#  - コードフェンス・字下げコード・行頭<は行全体を対象外
#  - インラインコード・リンクURL ]( … )・{{ … }}・HTMLタグ < … > は保護
#  - 日本語は部分一致。禁止表記が統一用語の一部なら前後の文脈を除外

BEGIN {
    nr = 0
    while ((getline line < terms) > 0) {
        if (line ~ /^[ \t]*#/ || line ~ /^[ \t]*$/) continue
        p = index(line, ":")
        if (p == 0) continue
        can = substr(line, 1, p - 1)
        gsub(/^[ \t]+|[ \t]+$/, "", can)
        rest = substr(line, p + 1)
        n = split(rest, vs, ",")
        for (i = 1; i <= n; i++) {
            v = vs[i]
            gsub(/^[ \t]+|[ \t]+$/, "", v)
            if (v != "") {
                nr++
                CAN[nr] = can
                VAR[nr] = v
            }
        }
    }
    close(terms)
    FENCE = 0
}

function apply_rules(chunk,    out, rest, lrest, lv, p, before, after, can, v, bc, ac, posc, skip) {
    for (r = 1; r <= nr; r++) {
        can = CAN[r]
        v = VAR[r]
        posc = index(can, v)
        if (posc > 0) {
            bc = substr(can, 1, posc - 1)
            ac = substr(can, posc + length(v))
        } else {
            bc = ""
            ac = ""
        }
        out = ""
        rest = chunk
        lv = tolower(v)
        while (rest != "") {
            lrest = tolower(rest)
            p = index(lrest, lv)
            if (p == 0) {
                out = out rest
                break
            }
            before = substr(rest, 1, p - 1)
            after = substr(rest, p + length(v))
            skip = 0
            if (bc != "" && length(before) >= length(bc) &&
                substr(before, length(before) - length(bc) + 1) == bc) {
                skip = 1
            }
            if (ac != "" && substr(after, 1, length(ac)) == ac) {
                skip = 1
            }
            if (skip) {
                out = out before substr(rest, p, length(v))
            } else {
                out = out before can
            }
            rest = after
        }
        chunk = out
    }
    return chunk
}

function convert_line(line,    out, buf, i, n, c, j, rest) {
    out = ""
    buf = ""
    i = 1
    n = length(line)
    while (i <= n) {
        c = substr(line, i, 1)
        if (c == "`") {
            rest = substr(line, i + 1)
            j = index(rest, "`")
            if (j > 0) {
                j = i + j
                out = out apply_rules(buf) substr(line, i, j - i + 1)
                buf = ""
                i = j + 1
                continue
            }
        } else if (c == "]" && substr(line, i, 2) == "](") {
            rest = substr(line, i + 2)
            j = index(rest, ")")
            if (j > 0) {
                j = i + 1 + j
                out = out apply_rules(buf) substr(line, i, j - i + 1)
                buf = ""
                i = j + 1
                continue
            }
        } else if (c == "{" && substr(line, i, 2) == "{{") {
            rest = substr(line, i + 2)
            j = index(rest, "}}")
            if (j > 0) {
                j = i + 1 + j
                out = out apply_rules(buf) substr(line, i, j - i + 1)
                buf = ""
                i = j + 1
                continue
            }
        } else if (c == "<") {
            rest = substr(line, i + 1)
            j = index(rest, ">")
            if (j > 0) {
                j = i + j
                out = out apply_rules(buf) substr(line, i, j - i + 1)
                buf = ""
                i = j + 1
                continue
            }
        }
        buf = buf c
        i++
    }
    return out apply_rules(buf)
}

{
    line = $0
    if (line ~ /^[ \t]*(```|~~~)/) {
        FENCE = !FENCE
        print line
        next
    }
    if (FENCE) {
        print line
        next
    }
    if (line ~ /^(    |\t)/) {
        print line
        next
    }
    if (line ~ /^[ \t]*</) {
        print line
        next
    }
    print convert_line(line)
}
