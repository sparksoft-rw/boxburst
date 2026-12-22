Read ../README.md first.

## Structure
```
Boxburst/
  App/        BoxburstApp, AppModel (screens, settings), RootView (sheets, HOOK button)
  Theme/      Brand, Theme, Skins, TextPainter
  Engine/     Piece, Pieces, Board, Engine, Solver, Dealer (pure Swift, no UI)
  Game/       GameStore, HookScript, PowerUpBar, Layout
    Stage/    GameScene + Tray, Drag, Burst, Words; HookPlayer, PieceNode, StageArt, StageTiming
  Data/       Levels, DemoBoards
  Features/   Home, Game, Journey, Skins, Settings
  Shared/     DesignCanvas, SunsetBackground, Controls, SheetPanel, Haptics
```

## Rules
- Pieces land only through `GameStore.place(_:)`.
- Colour literals only in `Theme/`. Words only in `Copy`.
- `Engine/` never imports UI. No random numbers in effects or HOOK MODE.
- Files under 300 lines. Animations under 350 ms unless a constant in `StageTiming` says otherwise.
- Use `SheetPanel`, not `.sheet`: system sheets would cover the HOOK MODE button.
- No network, analytics or permissions.
