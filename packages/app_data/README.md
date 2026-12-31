# app_data

The data an app shows, downloaded instead of shipped in it: an update of the app is small, and new data needs no update.

- The first time, `FirstDownloadApp` is the whole app: what the internet is needed for, how far the download is, and that it waits when there is no connection. It goes on by itself when there is one.
- The app opens as soon as the few files it opens with are there. The rest come while it is in use, with a line at the top (`DownloadStrip`) that says how much is left. A file that is opened before it came is downloaded then.
- Each time the app is opened it asks for the newest manifest. What differs is downloaded without a word, and is what the app opens with the next time.
- In a browser nothing is stored: each file is fetched as it is needed, and the browser keeps it.

The server has a manifest and files named by their hash. `apps/chassidus_archive` and `apps/emunas` use it.
