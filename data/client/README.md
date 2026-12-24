# Your client's files

Copy the `.tre` and `.toc` files of a pre-CU client (Publish 14, with Jump to
Lightspeed) here, about 2.8 GB. Or leave them where they are and name the folder once:

    ./build_server.sh --client <client folder>        # Windows: .\build_server.ps1 -Client <client folder>

The build reads the buildings' walls and floors and the cities' scenery from
them (`data/navigation/README.md`). Which archives:
`tools/client/publish14_archives.txt`. The `.toc` files are for later clients
(the Combat Upgrade), nothing reads them yet; the client's other files aren't
needed. The servers don't read this folder themselves.

The files belong to the game: they are not in the repository, git ignores
them, and they must not be committed or passed on with the server.
