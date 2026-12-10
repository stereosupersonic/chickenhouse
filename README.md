Chickenhouse
===========

[This is the source of Henaheisl.de](http://www.henaheisl.de)

Ned oft, aber wen dann gscheid!


------------

* Michael Deimel (stereosupersonic) - [m.deimel@deimel.de](mailto:m.deimel@deimel.de)


Backups
-------

* The `postgres_backup` accessory dumps `chickenhouse_production` daily at 2:00 UTC into
  `/home/stereosonic/backups/chickenhouse` on sun and keeps 30 days.
* At 4:00 UTC the `backup_offsite` accessory (rclone, run by `crond` from `config/backup/crontab`) uploads the newest
  dump unencrypted to `s3://chickenhouse-backups/daily/` (eu-west-1), on Sundays also to `weekly/`, on the 1st also to
  `monthly/` (`config/backup/upload.sh`), and pings `KUMA_PUSH_URL`; uptime-kuma alerts when a night's ping is
  missing. The bucket's lifecycle rules delete `daily/` after 7 days, `weekly/` after 35 and `monthly/` after 365,
  and older versions after 30. The IAM user behind `BACKUP_AWS_ACCESS_KEY_ID` and `BACKUP_AWS_SECRET_ACCESS_KEY` may
  only list, read and write this bucket, never delete.
* `bin/dbdownload [file]` fetches the newest dump from S3 into `latest.dump` (or `file`), reading the bucket from
  `config/deploy.yml` and the keys from `.kamal/secrets`, through rclone in Docker. Older dumps can be downloaded in
  the AWS console. Restore into a throwaway `postgres:17` container first (`--mount`, not `-v`: the colons in the
  dump's name break `-v`).
* `bin/dbsync [file]` replaces `chickenhouse_development` with the newest dump (fetched by `bin/dbdownload`) or with
  `file`, then runs `db:migrate` and `db:test:prepare`. It needs `pg_restore` 17 or newer, e.g. from
  `brew install libpq` with `/opt/homebrew/opt/libpq/bin` early in `PATH`. `bin/dbsync --server` dumps the live
  production database over SSH instead.
* `bin/kamal deploy` never touches accessories: a change needs `bin/kamal accessory reboot <name>`.
