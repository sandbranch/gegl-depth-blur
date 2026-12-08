# Test photos

`fetch.py` downloads the photo that `tests/photo.sh` renders, from
Wikimedia Commons, as a 1920 pixel wide rendition. It is CC0 (the
license was read on its Commons page; `manifest.json` has author,
license and page). It stays out of git to keep the repository small;
`fetch.py` makes the same set anywhere.

    tests/images/fetch.py

| File | What | Author | License |
|---|---|---|---|
| unter-den-linden-night.jpg | [Unter den Linden in Berlin at night](https://commons.wikimedia.org/wiki/File:Stra%C3%9Fe_unter_den_Linden_Berlin_at_night_with_Christmas_illumination_2023-12-17_06.jpg), lights in the trees | Leonhard Lenz | CC0 |

No other photos are used by the tests, and the user's own photos never.
