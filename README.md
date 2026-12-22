# Boxburst

An 8x8 block puzzle for iPhone. Drag pieces from the tray, fill rows and columns, burst them.
SwiftUI for screens, SpriteKit for the board. iOS 26, portrait, no backend, no packages.

## Run it
Open `ios/Boxburst.xcodeproj` in Xcode 26, pick an iPhone simulator, press Run.
Using a template project instead? Replace its app source folder with `ios/Boxburst/`.
On a device: set your team and change the bundle id `com.example.boxburst`.
App icon: drop `AppIcon-1024.png` on AppIcon in `Assets.xcassets`.

## File map (`ios/Boxburst/`)
| Path | What it holds |
|---|---|
| `Theme/Brand.swift` | Name, logo, every word (`Copy`, `PraiseWord`) |
| `Theme/Theme.swift` | Colours, gradients, fonts |
| `Theme/Skins.swift` | The four block skins, drawn in code |
| `Theme/TextPainter.swift` | Outlined lettering and capsules |
| `Engine/` | The rules, no UI: `Board`, `Piece`, `Pieces`, `Engine`, `Solver`, `Dealer` |
| `Game/GameStore.swift` | Game state, the one `place(_:)`, `autoplay` |
| `Game/HookScript.swift` | HOOK MODE as timed steps |
| `Game/PowerUpBar.swift` | The empty band under the tray |
| `Game/Layout.swift` | Positions on a 402x874 canvas |
| `Game/Stage/` | SpriteKit: scene, tray, drag, burst, words, timings, textures |
| `Data/` | `Levels.swift`, `DemoBoards.swift` (the hook board) |
| `Features/` | Home, Game, Journey, Skins, Settings |
| `App/`, `Shared/` | App shell, background, buttons, sheets, haptics |

## Change it
- **Rename**: `Brand.name` and `Copy` in `Brand.swift`; the home-screen name is the target's Display Name.
- **Recolour**: `Theme.swift`. Block colours are in `Theme.block(_:)`, the background in `sunsetTop/Middle/Bottom`.
- **Logo**: `Brand.logoTop` and `Brand.logoBottom` (letters and colours); the shape is in `LogoPainter`.
- **Add a piece**: one line in `Pieces.swift`, e.g. `PieceShape("plus", ".X./XXX/.X.")`, and add it to `all`.
- **Add a level**: one `Level` in `Levels.all`. Draw `rows` in colour letters and `items` with `s` or `d`.
  Goals are counted from the items. The same `seed` always deals the same trays.
- **Add a skin**: a case in `BlockSkin`, its title and colours, and a drawing function in `SkinPainter`.
- **Add a power-up**: a button in `PowerUpBar`. `Engine.solve(store.board, store.tray)` returns a plan
  (or nil) and `await store.autoplay(plan)` plays it through the real drop code.

Every drop goes through `GameStore.place(_:)`: the finger, HOOK MODE and autoplay.
Colours live only in `Theme/`.

## Filming
- **HOOK MODE**: tap the trophy spot (top-left, x 12-56, y 64-108) on any screen. Same run every time.
- **Reset to launch**: long-press the score.
- **New high score**: long-press the gear.

## One-prompt remixes
1. "Boxburst for your week: pieces are meetings, a full row frees an afternoon."
2. "Add a 💡 Solve button that shows where all three pieces go."
3. "Boxburst for kids: every burst says the colour's name."
