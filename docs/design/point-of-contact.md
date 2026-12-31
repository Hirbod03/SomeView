# Point of Contact

The design guide for Some View's drawings, colors and type.

![All 20 component drawings on one sheet, in five colors](specimens.png)

## The idea

Every component is drawn as a few flat shapes with one bright dot: the point of contact, where a finger meets the screen. The same drawings are used in the app and for the app icons, so they have to read at any size.

Everything the app teaches keeps its standard look. Buttons, pickers and other controls are never restyled to match the drawings.

## Drawings

The drawings are in `SomeView/Design/Specimen.swift`, each on a 100 × 100 square.

- **One point of contact.** Every drawing has exactly one, placed where someone would touch the component. It's a dot in the scheme's dot color, on a white disc.
- **Simple shapes.** Use capsules, circles and rounded rectangles, and repeat them where the component repeats.
- **Flat color.** No gradients, shadows or glows. Show depth by overlapping tones.
- **Shapes can leave the frame.** A row or a list can run off the edge to suggest there's more. Shapes that run off the sides need to reach the edges of a frame about twice as wide.
- **No labels.** The drawing should work without words.

## Color

The app has five color schemes, and people choose one in Settings. A scheme changes the colors and never the shapes. Each is a `Palette` in `SomeView/Design/Palette.swift`.

A scheme gives each lesson group its own color in three tones: a field for the ground, a shade for parts at rest and a tint for the part in use. These are the colors of Iris, the default:

| Group | Color | Field | Shade | Tint |
| --- | --- | --- | --- | --- |
| Actions | Magenta | `#C4246B` | `#941548` | `#FFC0D6` |
| Input | Violet | `#4B32C3` | `#33209A` | `#CBBFFF` |
| Display | Sky blue | `#A9D3F5` | `#6FAEDD` | `#17396B` |
| Layout | Green | `#0E5A4A` | `#073F33` | `#9FE0C6` |
| Getting around | Yellow | `#F4D03F` | `#D3AB12` | `#4D3B00` |

Each scheme also has one color for the dot, which belongs to no group. In Iris it's coral, `#FF4B33`. In the app it marks what comes next, so don't use it as decoration.

App icons also have a dark version, with its own tones for each group, and a gray one that iOS tints.

## Type

Titles use New York, the system's serif font, through `Font.display`. Everything else uses the system font. Text grows with the reader's text size.

Show small counts as things you can count, such as one dot for each lesson, instead of a bar.
