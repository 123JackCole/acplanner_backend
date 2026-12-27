# Game data

The bugs, fish, fossils and villagers that `db/seeds.rb` loads into the database.

**Source:** [Nookipedia](https://nookipedia.com/), the community-run Animal Crossing wiki. Its text is available under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), and so are these files. The MIT license of this repository doesn't cover them.

**Pictures** are links to Nookipedia's image server, not copies. They belong to their owners. Animal Crossing is a trademark of Nintendo, which has no connection to this project.

**Changes made:** the entries were collected through Nookipedia's original API between May 2020 and April 2023, using the newest copy of each.

- Four bugs had two names run together, such as "Giant StagGiant Beetle". They now have their New Horizons name.
- Missing values are "N/A", which the frontend hides.
- 57 picture links no longer worked and now point to a current picture on the same server. For most fossils that is the icon of one part.

**Known gaps**

- Anchovy and Frog are missing from the fish. The original API never returned them.
- Prices, times and months often cover several games in one text, without a space where the wiki had a line break.
