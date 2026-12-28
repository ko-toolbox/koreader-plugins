# Spec — Tic-Tac-Toe, classic and ultimate (`tictactoe`)

> **Version 1.1 — 2026-12-28.** Status: **validated** (owner, 2026-12-28). 1.1: classic mode added, id `tictactoe` (owner, 2026-12-28).
> Scenario prefix: **`UT`**.
> Repositories: new `tictactoe.koplugin` (repo `ko-toolbox/tictactoe.koplugin`,
> created after the owner's GO), monorepo (`categories.json`, manifest).

## 1. Context and goal

The Cobalt catalogue for Kobo has a plain tic-tac-toe. On 2026-12-28 the
owner asked for one plugin with two games: the classic 3×3 board, and the
ultimate variant, nine small tic-tac-toe boards inside a big one. In the
ultimate game the cell you play in a small board sends your opponent to the
matching small board, so every move is both local and strategic. Both play
against the computer or between two people on one reader. It fits the fleet's board
games (`connect4`, `othello`, `gomoku`) and plays well on e-ink: one tap per
move, no animation.

No `*.koplugin` repo uses the id `tictactoe` (GitHub search, 2026-12-28).

## 2. Decisions

| # | Decision | Reason |
| --- | --- | --- |
| D1 | Id `tictactoe`; display name "Tic-Tac-Toe" / "Morpion". Category `board`. A "Game" menu entry switches between **Classic** (3×3) and **Ultimate** (9 boards); Ultimate is the default. | Generic names, no trademark. One plugin, as the owner asked; the classic game is the quick one, the ultimate one the deep one. |
| D1b | Classic rules: 3×3, X starts, three in a row wins, full board with no line is a draw. | The usual game. |
| D2 | Ultimate: standard rules. X starts. A move in cell *k* of a small board sends the opponent to small board *k*. If that board is won or full, the opponent plays in any open board. A won board is closed. A full board with no line counts for nobody. Three won boards in a row win the game; no line possible and no move left is a draw. | The most widely played rule set; the variants change the strategy and can come later. |
| D3 | In both games: 1 player (against the computer: Easy, Medium, Hard; the player picks X or O) or 2 players on one reader. | Owner's choice, 2026-12-28. Same modes as `connect4`. |
| D4c | Classic computer: Hard plays perfectly (full minimax, it never loses); Medium blocks and wins immediate threes but otherwise picks at random half the time; Easy plays at random except for taking an immediate win. | Perfect play on 3×3 is trivial to compute, so the levels are made by its mistakes; Hard draws against a perfect player, which is the expected outcome. |
| D4 | Ultimate computer, in the plugin's own `ai.lua`: Monte Carlo tree search with a time budget (Easy: short budget and wider exploration; Hard: worst move ≤ 2 s on the Kobo, ≈ 80 ms on the Mac). It never misses an immediate game win and blocks an immediate game loss at every level above Easy. | MCTS suits this game, which has no simple evaluation. Own file, no game-common module (`docs/ROADMAP.md`, `mcts.lua` decision of 2026-12-09). |
| D5 | Classic display: 3 large cells per row, centred. Ultimate display: 9×9 cells drawn as 3×3 small boards with thick separators. Boards where the player may move are framed; the others are greyed. A won board shows one large X or O over it. The last move is marked. | Monochrome e-ink: no colour, shapes and grey levels only. 9×9 cells are ≥ 7 mm in portrait (no zoom needed); landscape is checked (D7). |
| D6 | Undo: against the computer, it takes back the computer's move and the player's; two players, the last move. Save and resume at any time. Wins, losses and draws are counted per game and per level (ScoreTracker). | The fleet's board-game contract. |
| D7 | A board whose cells fall under 7 mm in landscape gets `board_zoom` (`docs/dev/NEW_PLUGIN.md`). | Fleet rule for small cells. |
| D8 | No Daily Challenge, no hint. | A two-player game, not a puzzle. |

## 3. Expected behaviour

**Lot 1 — rules and two players.** Both games, rules engines, two players
on one reader, Undo, save/resume, rules popup EN/FR, fleet menu (New game,
Game, Players, Level, Rules).

**Lot 2 — the computer.** Three levels in each game, side choice, statistics
per game and level, time bounds.

**Lot 3 — release** (after the owner's GO): repo created, category, README
with screenshot, manifest, release per `docs/dev/RELEASE.md`.

## 4. Acceptance criteria

Rules: `~/.claude/agent-kit/templates/specs/_GABARIT.md` §4. Each `@auto`
scenario has a test whose name starts with its id.

### Lot 1 — rules and two players

```gherkin
# language: en
Feature: Tic-Tac-Toe rules, classic and ultimate

  @auto
  Scenario: [UT-L1-14] Classic: three in a row wins
    Given a classic game
    When X completes a row, a column or a diagonal
    Then X wins and no move is allowed

  @auto
  Scenario: [UT-L1-15] Classic: a full board with no line is a draw
    Given a classic game with 8 cells filled and no line
    When the last cell is played without completing a line
    Then the game ends in a draw

  @auto
  Scenario: [UT-L1-16] Switching game starts a new game of the other kind
    Given an ultimate game in progress
    When the player chooses Classic in the Game menu and confirms
    Then a new classic game starts
    And choosing Ultimate again starts a new ultimate game

  @auto
  Scenario: [UT-L1-17] Each game kind resumes after closing
    Given a classic game in progress
    When the plugin is closed and reopened
    Then the classic game is restored in the same position

  # Ultimate game rules below

  @auto
  Scenario: [UT-L1-01] The first move can go anywhere
    Given a new game
    Then X may play in any of the 81 cells

  @auto
  Scenario: [UT-L1-02] A move sends the opponent to the matching board
    Given a new game
    When X plays the top-right cell of the centre board
    Then O may only play in the top-right board

  @auto
  Scenario: [UT-L1-03] Sent to a won board, the player moves freely
    Given the top-right board won by X
    When O plays a top-right cell of another board
    Then X may play in any open cell of any board that is not won or full

  @auto
  Scenario: [UT-L1-04] Sent to a full board, the player moves freely
    Given the centre board full with no line
    When a move sends the next player to the centre board
    Then that player may play in any open board

  @auto
  Scenario: [UT-L1-05] A won board is closed
    Given the left board won by O with empty cells left
    Then no move is allowed in the left board

  @auto
  Scenario: [UT-L1-06] Three boards in a row win the game
    Given X has won the top-left and centre boards
    When X wins the bottom-right board
    Then X wins the game and no move is allowed

  @auto
  Scenario: [UT-L1-07] A drawn small board counts for nobody
    Given the top row of boards: X won, drawn, X won
    Then nobody has won the game yet

  @auto
  Scenario: [UT-L1-08] No move left and no line is a draw
    Given a position where the last open cell is played without completing a line of boards
    Then the game ends in a draw

  @auto
  Scenario: [UT-L1-09] Undo restores the previous position
    Given a two-player game after 5 moves
    When the player taps Undo twice
    Then the position, the player to move and the allowed boards are those after 3 moves

  @auto
  Scenario: [UT-L1-10] A game resumes after closing
    Given a game in progress with O to move, sent to the left board
    When the plugin is closed and reopened
    Then the same position, player to move and allowed boards are restored, without starting a new game

  @auto
  Scenario: [UT-L1-11] A broken or unknown save is ignored safely
    Given a saved state with an unknown version or an impossible position
    When the plugin opens
    Then a new game starts without error

  @auto
  Scenario: [UT-L1-12] Nothing heavy at load
    When KOReader loads the plugin
    Then the screen, board and AI modules are not loaded until the game opens

  @manuel
  Scenario: [UT-L1-13] The board reads clearly on the Aura
    Given a game in the middle, in portrait and in landscape, FR and EN, at 212 dpi
    And also with Display set to large text, thick lines and controls on the left
    Then the allowed boards stand out from the greyed ones
    And won boards show a large X or O
    And the last move is visible
```

### Lot 2 — the computer

```gherkin
# language: en
Feature: Playing against the computer

  @auto
  Scenario: [UT-L2-10] Classic Hard never loses
    Given every possible line of play by the player, as X and as O
    When the computer plays Hard in the classic game
    Then it never loses

  @auto
  Scenario: [UT-L2-11] Classic Easy can be beaten
    Given 100 classic games of a simple winning player against Easy
    Then the player wins at least a third of them

  # Ultimate game below, unless stated

  @auto
  Scenario: [UT-L2-01] The computer only plays legal moves
    Given 200 random positions at each level
    When the computer moves
    Then every move is in an allowed board and an empty cell

  @auto
  Scenario: [UT-L2-02] The computer takes an immediate game win
    Given a position where one move wins the game for the computer
    When the computer moves at any level
    Then it plays that move

  @auto
  Scenario: [UT-L2-03] The computer blocks an immediate game loss
    Given a position where the player would win the game with one move, and the computer can prevent it
    When the computer moves at Medium or Hard
    Then it prevents it

  @auto
  Scenario: [UT-L2-04] Levels really differ
    Given 40 games Hard against Easy from random openings, sides alternated
    Then Hard wins at least 80 % of them

  @auto
  Scenario: [UT-L2-05] The computer answers in time
    Given the 20 most open positions of a game
    When Hard moves on the Mac
    Then no move takes more than 80 ms of CPU, scaled by SPEC_TIME_FACTOR

  @auto
  Scenario: [UT-L2-06] The computer is deterministic per seed
    Given the same position and the same random seed
    Then the computer plays the same move twice

  @auto
  Scenario: [UT-L2-07] Undo against the computer takes back a full turn
    Given a game against the computer after the computer's reply
    When the player taps Undo
    Then the position is the one before the player's last move, with the player to move

  @auto
  Scenario: [UT-L2-08] Results are counted per level
    Given a Medium game won by the player
    Then the ultimate Medium statistics show one more win and the other games and levels are unchanged

  @manuel
  Scenario: [UT-L2-09] The computer feels right on the Kobo
    Given a Hard game on the Aura
    Then each computer move comes in under 2 seconds and the screen shows it is thinking
```

### Lot 3 — release

```gherkin
# language: en
Feature: Tic-Tac-Toe in the fleet

  @auto
  Scenario: [UT-L3-01] Fleet checks pass
    When run_specs, check_i18n, check_globals and check_lua run on tictactoe
    Then they all pass, with 0 i18n conflicts

  @manuel
  Scenario: [UT-L3-02] Installed from the Plugin Manager
    Given a release made after the owner's GO
    When the plugin is installed on the Kobo from the Plugin Manager
    Then it appears under Board games, and a classic and an ultimate game against the computer can be finished
```

## 5. Impacts outside the scope

- `.github/scripts/categories.json`: `"tictactoe": "board"`, which
  regenerates `game-common/game_categories.lua` (ships with the next
  game-common release).
- `docs/README.md` plugin list; monorepo submodule added.
- No change to existing plugins.

## 6. Open questions

| # | Question |
| --- | --- |
| Q1 | Rule variant as an option later: a drawn small board counting for both players? |
| Q2 | A two-readers mode (`game-common/duo.lua`, like `navalduel`) in a later version? Not in this version (owner, 2026-12-28). |
