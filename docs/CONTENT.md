# Your server's own content

A server can add to the game and change it: new objects, textures, texts, table
rows, worlds. Players need the files for that. `tools/content/build.py` makes
them from one folder, a *content pack*. The result is one folder for a normal
web server; every client loads the same archives from it.

    python3 -I tools/content/build.py check tools/content/example --client "<client folder>"
    python3 -I tools/content/build.py build tools/content/example --client "<client folder>" --out <web folder>

`<client folder>` is the client your players use, with its archives. It is only
read. If it has several `.cfg` files with `searchTree` lines, name the right one
with `--cfg`.

## The pack

| | |
|---|---|
| `pack.json` | `name` (small letters, digits, `_`), `title` for people, `base`: `precu`, `cu` or `nge` |
| `files/` | Whole files at the paths the client knows them by, e.g. `files/texture/wall.dds`. A file the client has already is replaced |
| `tables/` | Changes to the client's datatables: `tables/datatables/badge/badge_map.csv` changes `datatables/badge/badge_map.iff` |
| `strings/` | Changes to its texts: `strings/en/item_n.csv` changes `string/en/item_n.stf`, or makes it if there is none |
| `objects.csv` | New objects made from ones there are |
| `sql/` | What the database needs for it, `001_what_it_does.sql` and so on |

All but `pack.json` can be left out. The `.csv` files are UTF-8; a line that
begins with `#` is skipped.

**Tables.** The first line names the columns the file is about. The columns with
a `*` find the row (without any, it is the first column). A row that is there is
changed, any other is added at the end. An empty cell leaves the row as it is; in
a new row it means the column's default. `<empty>` is an empty text. Columns with
named values take the name or the number.

**Texts.** Two columns, `name` and `text`.

**Objects.** `template` is the new object, `parent` the one it is made from. The
other columns say what is different: `objectName`, `detailedDescription`,
`lookAtText` (as `file:name` of a text), `appearanceFilename`,
`portalLayoutFilename`, `clientDataFile`. Empty ones stay as in the parent. The
client finds an object's template by the checksum of its name, in a list; the
tool adds every new template to that list, also those in `files/`.

Only merge what you change. A table put into `files/` as a whole replaces
everything other packs and later versions have in it.

Programs, scripts and settings are refused: a pack holds what the client shows.

## What is built

| | |
|---|---|
| `NAME_0001.tre`, … | The archives, in the original format. Later ones win |
| `content.json` | What there is: version, and each archive with its size and checksums (SHA-256 and MD5), in load order |
| `NAME_live.cfg` | The client's own search list with the archives on top, for the original client |

Every build after the first writes one more archive with only what is different,
so players load little. What was taken out of the pack goes back to what the
client had. A name is never used twice, so nobody is left with an old file.
`--full` starts over with one archive. The archives named as no longer needed
can be deleted a while later.

Upload the archives first and `content.json` last.

**The original client** takes the archives into its folder, and
`NAME_live.cfg` in place of the file with its `searchTree` lines.
A launcher can do both: the list has everything it has to compare.

**Our own client** loads everything by itself. The login server tells it the
address of the web folder: `ContentAddress` in `config/loginserver.cfg`. (For a
server that doesn't, the player can enter it on the login's galaxy map.) The
client asks before the first load, checks every archive and gets later changes
without asking. The original client doesn't ask for the address and is never told.

**On top of another pack.** `--on-top-of <web folder of the other pack>` merges
into that pack's tables instead of the client's. Its archives are copied into
this pack's folder and listed there, so players need only this one address. Build
again whenever the other one changes.

## The server's side

Copy or link the pack's `sql/` to `mmoserverdb/custom/NAME/`. `setup.sh update`
runs each file once, after the server's own migrations, and git leaves the folder
alone. A file has to be safe to run twice.

The server knows an object by the same template, without `shared_`:
`object/tangible/example/lamp.iff` for `object/tangible/example/shared_lamp.iff`.

Worlds of your own also need their heights on the server, see
`tools/heightmaps`.

## Not there yet

* Removing rows from a table or texts from a file; put the whole file into `files/`.
* Clients whose archives are encrypted can't be read, and are not supported.
