#!/BSD/sh
# Tie off-link replies to the interface they arrived on.
# Do not use if-bound: multipath would drop replies that return on the other NIC.
# Do not reply-to local subnet traffic: that blackholes LAN hosts via the gateway.
set -eu
out=/etc/pf.tether.conf
{
	echo "set skip on lo0"
	echo "pass out all keep state"
	echo "pass in on bge0 reply-to (bge0 192.168.1.1) inet from ! 192.168.1.0/24 to any keep state"
	netstat -rn -f inet | awk '
		$1 == "default" && ($4 == "ue0" || $4 == "ue1") {
			split($2, o, ".")
			subnet = o[1] "." o[2] "." o[3] ".0/24"
			printf "pass in on %s reply-to (%s %s) inet from ! %s to any keep state\n", $4, $4, $2, subnet
		}'
	echo "pass in all keep state"
} > "$out"
kldload pf 2>/dev/null || true
pfctl -f "$out"
pfctl -e 2>/dev/null || true
pfctl -s rules
