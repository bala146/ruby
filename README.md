How to run the log files
1. Save the script

Create the file (recommended location):

sudo vi log_cleanup.rb

2. Set permissions
sudo chmod +x log_cleanup.rb

3. Run

sudo /opt/admin-scripts/log_cleanup.rb

4. Verify output

Check activity log:

sudo tail -f /var/log/log_cleanup_activity.log

You should see entries like:

Compressed: /var/log/syslog → /var/log/syslog.gz
Deleted old gzip: /var/log/syslog.1.gz
