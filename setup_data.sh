# Data management functions
# Backup
# Archiving
# rsync jobs
# Log files
# rsync format = <minute> <hour> <day_of_month> <month> <day_of_week> <user> <command>
# TODO - create /var/log/rsync

create_rsync_cron_job()
{
	# TODO
	# User input for schedule/user/command
	declare -a arr_sched=("minute" "hour" "day_of_month" "month" "day_of_week")
	mkdir -p /var/log/rsync # Create directory if it doesn't exist
	read -p "Job name: " jobname
	read -p "Job user: " jobuser
	read -p "Job command: " jobcmd
	
	strjob="*/5 * * * * $jobuser $jobcmd --log-file=/var/log/rsync/rsync_$jobname.log"
	touch "/var/log/rsync/rsync_$jobname.log"
	printf "$strjob" >> /etc/cron.d/$jobname
	#vi /etc/cron.d/rsync_backup_cluster
	#*/5 * * * * rsync -avP /data/current/ /data/backup/cluster/ --log-file=/var/log/rsync.log
	#sudo rsync -avP /data/current/bin /data/backup/cluster/local --log-file=/var/log/rsync.log
	read -p "Job created, press enter to continue"
}
