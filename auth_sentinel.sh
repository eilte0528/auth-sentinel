#!/bin/bash

THRESHOLD=3
LOG_FILE="$1"

echo "Scanning authentication logs for brute-force activity (Threshold: $THRESHOLD)..."
echo "--------------------------------------------------------------------------"

if [ -n "$LOG_FILE" ]; then
    if [ ! -f "$LOG_FILE" ]; then
        echo "[!] Error: Log file '$LOG_FILE' not found."
        exit 1
    fi
    LOGS=$(grep "Failed password" "$LOG_FILE")
else
    LOGS=$(journalctl -u sshd --no-pager 2>/dev/null | grep "Failed password")
fi

if [ -z "$LOGS" ]; then
    echo "[+] Clean: 0 failed password attempts detected."
    exit 0
fi

ALERT_FOUND=0

while read -r COUNT IP; do
    if [ "$COUNT" -ge "$THRESHOLD" ]; then
        echo "[!] BRUTE-FORCE ALERT: $IP failed $COUNT times (Threshold: $THRESHOLD)"
        ALERT_FOUND=1
    else
        echo "[*] Notice: $IP failed $COUNT time(s) (Below threshold)"
    fi
done < <(echo "$LOGS" | awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' | sort | uniq -c | sort -nr)

if [ "$ALERT_FOUND" -eq 0 ]; then
    echo "[+] Clean: No IP exceeded the brute-force threshold."
fi

