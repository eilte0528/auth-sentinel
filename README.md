# Authentication & Brute-Force Detector (`auth-sentinel`)

A Bash log-analysis tool that inspects `systemd` `sshd` journals or custom authentication log files to detect and alert on brute-force login attempts exceeding a configurable failure threshold.

## Concepts Practiced
- **Dynamic Log Field Extraction (`awk`):** Locating the `"from"` token dynamically (`$(i+1)`) so source IPs are parsed accurately across both valid-user and `invalid user` SSH log formats.
- **Frequency Aggregation (`sort | uniq -c | sort -nr`):** Grouping and ranking offending IP addresses by total failed login attempts.
- **Threshold Alerting (`while read` & `-ge`):** Iterating over aggregated counts in Bash to separate isolated typos from active brute-force attacks.

## Usage

Make the script executable:
```bash
chmod +x auth_sentinel.sh
