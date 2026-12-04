# Radarr-Sonarr Expiry Days
Scripts that will remove items (from disk) in Sonarr/Radarr after a period of days.

I couldn't find a tool that was going to do what I wanted, so I came up with these scripts. You can use the Tag function of Sonarr or Radarr to set an expiration date that will remove the item and unmonitor it. Simply Tag your item in this format: expire-90d

When the script runs it will poll each item looking for a tag in that format. In the example above, anything older that 90 days will be removed. The number can be anything, even beyond the number of days in 1 year if you want to keep items for awhile.

The removal is based on the *date the item was added to Sonarr or Radarr*, **not** the original air date of the episode or the release date of the movie.

Sonarr/Radarr differences:

Sonarr will un-monitor the episode and remove it from disk. It will not remove the Series from Sonarr when ended or when it runs out of episodes. In many cases, a series is renewed after it was marked as "ended" and to do otherwise might cause you to miss seasons.

Radarr will both remove the item from disk and remove the Movie from Radarr once the expiration date is hit.

# Usage

Invoking these scripts without the --apply flag is a dry-run mode. It shows you what will be removed. Call them with the --apply flag once you're confident that they are working and will remove what you expect. You can then set them up with cron or the timer of your choice to periodically run and clean up your library.
