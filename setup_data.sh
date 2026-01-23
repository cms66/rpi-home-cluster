# Data management functions

create_rsync_cron_job()
{
	# <minute> <hour> <day_of_month> <month> <day_of_week> <user> <command>
	#vi /etc/cron.d/rsync_backup_cluster
	#*/5 * * * * rsync -avP /data/current/ /data/backup/cluster/ --log-file=/var/log/rsync.log
	#sudo rsync -avP /data/current/bin /data/backup/cluster/local --log-file=/var/log/rsync.log
	read -p "Work in progress"
}
