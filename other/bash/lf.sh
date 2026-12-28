# ~/.bashrc
# Combines ls -lh and du -sh *
lf() {
    ls -lh --color=never "$@" | awk '
	NR==1 { print; next }
	{
		name=""
		for (i=9; i<=NF; i++) name = (name=="" ? $i : name" "$i)
		if ($1 ~ /^d/) {
            		cmd = "du -sh -- \"" name "\" 2>/dev/null | cut -f1"
            		cmd | getline size
            		close(cmd)
            		$5 = size
        	}
		printf "%-10s %3s %-6s %-6s %6s %3s %2s %5s %s\n", $1, $2, $3, $4, $5, $6, $7, $8, name
	}'
}
