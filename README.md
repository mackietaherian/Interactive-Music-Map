# Interactive Music Map

A randomly generated map that plays music as you explore it, made in SuperCollider. Move the mouse toward a rock, tree, pond or bird, and its layers of music fade in. Move away, and they fade out.

Made by Mackie Taherian for Algorithmic Computer Music (CPSC 431) at Yale University, fall 2023.

[![The map, with letters for rocks, trees, ponds and a bird](docs/screenshot.jpg)](docs/demo.mp4)

**48-second demo, with sound:**



https://github.com/user-attachments/assets/cc1c7ebe-fddd-444c-b259-f252c920f428



## What's on the map

| Letter | Feature | Music |
| --- | --- | --- |
| `M` | Rock | 3 layers of percussion |
| `+` | Tree | 2 layers |
| `O` | Pond | 2 layers |
| `B` | Bird | 1 layer that moves as the bird flies back and forth |

## How it works

- Every run creates a new map, with a random number of rocks, trees and ponds in random places and one of four background colors.
- The program tracks the mouse and measures its distance to every feature.
- The closer you get, the louder that feature plays and the more of its layers join in.

## Running it

1. Install [SuperCollider](https://supercollider.github.io) and the [sc3-plugins](https://supercollider.github.io/sc3-plugins/) version that matches it.
2. Open `music_map.scd` in SuperCollider.
3. Start the sound server with Cmd+B (Mac) or Ctrl+B (Windows and Linux).
4. Click inside the big block of code and press Cmd+Return (Mac) or Ctrl+Enter (Windows and Linux).
5. Move the mouse around the map. Closing the window stops the music.

Start with the volume low, because sounds get louder when you are close to several features.

## Credits and license

The song is based on a theme from *Pikmin 2*, and the instrument sounds come from other SuperCollider users. See [CREDITS.md](CREDITS.md) for everyone involved.

The code is shared under the [GNU General Public License v3.0](LICENSE), the license used by the sound collection it builds on. The license does not cover the *Pikmin 2* music.
