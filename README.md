# Flappy Face

A Flappy Bird clone for iOS where you upload your own face (or a friend's) to replace the bird. Built with Swift, SpriteKit, and SwiftUI.

## Features

- **Face Upload** - Pick any photo from your camera roll. It gets automatically cropped into a circle and becomes your bird
- **Classic Flappy Gameplay** - Tap to flap, dodge the pipes, chase the high score
- **High Scores** - Top 10 leaderboard persisted locally with name and date
- **Difficulty Progression** - Pipes get faster and gaps get tighter as your score climbs
- **Polished Visuals** - Parallax clouds, pipe caps, bird tilt physics, death animation with screen flash

## How to Play

1. Launch the app
2. Tap **Upload Your Face** to select a photo (or play with the default smiley)
3. Tap **PLAY**
4. Tap anywhere to flap and navigate through the pipes
5. Each pipe pair passed = 1 point
6. Hit a pipe or the ground = game over
7. Enter your name to save a high score

## Controls

| Action | Input |
|--------|-------|
| Flap   | Tap anywhere on screen |

## Getting Started

### Requirements

- Xcode 15+
- iOS 17.0+
- Swift 5.0+

### Build & Run

1. Clone this repository
2. Open `FlappyFace/FlappyFace.xcodeproj` in Xcode
3. Select an iOS simulator or device
4. Press **Cmd + R** to build and run

No external dependencies - everything uses Apple frameworks (SpriteKit, SwiftUI, PhotosUI).

## Project Structure

```
FlappyFace/
  FlappyFace/
    App/
      FlappyFaceApp.swift         # App entry point
      ContentView.swift           # Root navigation view
    Views/
      StartScreenView.swift       # Title screen with face upload
      GameOverView.swift          # Score display and high score entry
      HighScoresView.swift        # Full leaderboard
      FacePreviewView.swift       # Circular face preview component
    Game/
      GameScene.swift             # SpriteKit game: bird, pipes, physics, scoring
      GameViewController.swift    # UIKit controller hosting SpriteKit
      GameViewRepresentable.swift # SwiftUI bridge for SpriteKit
    Models/
      ScoreEntry.swift            # High score data model
      GameState.swift             # App navigation state
    Managers/
      FaceManager.swift           # Image upload, crop, circular mask
      ScoreManager.swift          # UserDefaults high score persistence
```

## Architecture

- **SpriteKit** handles all game rendering: bird physics, pipe spawning, collision detection, scoring
- **SwiftUI** handles menu screens: start, game over, high scores
- **GameViewRepresentable** bridges UIKit/SpriteKit into SwiftUI
- **FaceManager** crops uploaded photos to a centered square, clips to a circle, and converts to an SKTexture
- **ScoreManager** persists top-10 scores in UserDefaults as JSON

## License

MIT
