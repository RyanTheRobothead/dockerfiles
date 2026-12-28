# dockerfiles

> One repo to rule the Dockerfiles, one repo to find them, one repo to bring them all, and on the server bind them.

# How Do?

Make sure you've installed Docker and Docker Compose, then run `docker-compose up -d`. Boom, done.

# First Time Configuration Notes

Notes to me, for when I inevitably have to set all this up again and have forgotten how.

## Ark

### Wiki.js

* Create a `secret.env` and set `POSTGRES_PASSWORD` and `DB_PASS`.
* Port is 3000

### Plex

* Plex requires that you set a claim code, retrieved from [plex.tv/claim](https://www.plex.tv/claim). It expires after like 4 minutes, so get the claim code and set it in docker-compose.yml just before first start.
* Needs port 32400 forwarded from router.
* Create a `~/data/media/movies` and `~/data/media/tv`, and make sure they're owned by your user.

### Calibre

https://github.com/apprenticeharper/DeDRM_tools/releases/download/7.0.0b4/DeDRM_plugin_7.0.0b4.zip

## Havoc

### qBittorrent

* The web portal is at port 8080 by default. Default username/password is `admin`/`adminadmin`.
* Change the default user and password.
* Set default save path to /media/downloads

### Jackett

* Default port is 9117.
* Disable auto updates.

### Sonarr

* Default port is 8989.
* Add Jackett indexers using Torznab
* Add qBittorrent to Download Client
* Add path to `/media/tv`. If you get error `Folder not writable by user abc`, you probably need to `chown` the folder to your user.

### Radarr

* Default port is 7878
* Add Jackett indexers using Torznab
* Add qBittorent to Download Client
* Add path to `/media/movies`

### Bazarr

* Default port is 6767. It has no login until you set one: in the General settings, under Security. Choose Form; Basic answers 401, which fails the Gatus check.
* If you fill in Allowed hosts, include `aegis`, or the Gatus check fails.
* First add subtitle providers and a language profile, and set the profile as the default for series and movies. Bazarr only applies the default to what it adds afterwards, so do this before connecting Sonarr and Radarr, though its tour starts with them. Otherwise, mass-edit the profile onto the existing series and movies.
* Then add Sonarr (`localhost`, port 8989) and Radarr (`localhost`, port 7878) with their API keys. The tour advises against `localhost` in Docker, but here they share gluetun's network.
* Leave the path mappings empty: all three see the library at `/media`.

### Subgen

Generates subtitles from the audio when Bazarr's providers have none good enough. It has no web page; set it up in Bazarr:

* First let the providers work through the backlog. One that reaches its download limit is left out of searches, and Subgen would fill in for it.
* Add the Whisper provider with the endpoint `http://localhost:9000`, and test the connection.
* In the subtitle processing settings, turn on "Use Whisper as Fallback for Automated Searches". Leave the import option off: other providers often have nothing yet right after a release.
* The scheduled search, every 6 hours by default, still generates subtitles for new releases. So keep subtitle upgrades on, and consider raising their window from 7 days to 30: they replace a generated subtitle when a provider gets a good one.
* The minimum scores decide what counts as good enough. Don't lower them for Subgen's sake: the fallback ignores them.
* If you use automatic audio synchronization, exclude `whisperai` from it.

# Looking for More?

[🌐 ryandlewis.dev](https://ryandlewis.dev)
