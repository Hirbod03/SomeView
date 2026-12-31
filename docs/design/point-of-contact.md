# Point of Contact

The design guide for TapLab's drawings, colors and type.

![All 20 component drawings on one sheet, in five colors](specimens.png)

## The idea

Every component is drawn as a few flat shapes with one orange dot: the point of contact, where a finger meets the screen. The same drawings are used in the app and for the app icons, so they have to read at any size.

Everything the app teaches keeps its standard look. Buttons, pickers and other controls are never restyled to match the drawings.

## Drawings

The drawings are in `TapLab/Design/Specimen.swift`, each on a 100 × 100 square.

- **One point of contact.** Every drawing has exactly one, placed where someone would touch the component. It's an orange dot on a white disc.
- **Simple shapes.** Use capsules, circles and rounded rectangles, and repeat them where the component repeats.
- **Flat color.** No gradients, shadows or glows. Show depth by overlapping tones.
- **Shapes can leave the frame.** A row or a list can run off the edge to suggest there's more. Shapes that run off the sides need to reach the edges of a frame about twice as wide.
- **No labels.** The drawing should work without words.

## Color

Each lesson group has its own color in three tones: a field for the ground, a shade for parts at rest and a tint for the part in use. They're defined in `TapLab/Design/Pigment.swift`.

| Group | Color | Field | Shade | Tint |
| --- | --- | --- | --- | --- |
| Actions | Vermilion | `#D63C22` | `#A82913` | `#FFC4B0` |
| Input | Teal | `#00656F` | `#004750` | `#9FDCD3` |
| Display | Rose | `#F3A3BC` | `#D9708F` | `#7A1F45` |
| Layout | Cobalt | `#2A49D0` | `#1B329C` | `#B4C5FF` |
| Getting around | Marigold | `#F7B32B` | `#D88C0A` | `#6B3208` |

The orange, `#FF6A13`, belongs to no group. In the app it marks what comes next, so don't use it as decoration.

App icons also have a dark version, with its own tones for each group, and a gray one that iOS tints.

## Type

Titles use New York, the system's serif font, through `Font.display`. Everything else uses the system font. Text grows with the reader's text size.

Show small counts as things you can count, such as one dot for each lesson, instead of a bar.
