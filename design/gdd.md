# Tide Pool: Game Design Document

Version 1.0.0

## Pitch

The tide is out, and one small rock pool is cut off from the sea. You feed the creatures trapped inside by dropping food into the water. The fast fish want to eat everything, while the slow creatures on the floor can starve if you feed carelessly. Keep all three species alive until the tide comes back in.

One screen, one loop, one run of about 90 seconds.

## Core loop

1. Click anywhere in the pool to drop a food pellet.
2. The pellet sinks. Fish can catch it on the way down, and creatures on the floor can eat it once it lands.
3. Every creature grows hungrier over time. A creature that reaches empty hunger starves and fades away.
4. The tide bar fills over the run. When it is full, the sea returns:
   - You **win** if every species still has at least one living member.
   - You **lose** as soon as any species has none left.

The skill is placement. Drop food far from the gobies so it reaches the floor, close to a sea star so it reaches the pellet before it rots, and keep the crabs from taking it first.

## Creatures

Every creature has a hunger meter that drains at its own rate and refills when it eats a pellet. Each creature looks for the nearest pellet it can eat within its sense radius and moves toward it. With nothing in range it wanders.

| Species | Starts with | Speed | Eats from | Hunger lasts | Sense radius | Notes |
|---|---|---|---|---|---|---|
| Goby | 4 | Fast (220 px/s) | Water (sinking pellets) | 20 s | 300 px | Darts in straight lines and takes most pellets near it. |
| Hermit crab | 3 | Medium (90 px/s) | Floor (landed pellets) | 30 s | 200 px | Walks only along the floor, never over rocks. |
| Sea star | 2 | Slow (25 px/s) | Floor (landed pellets) | 45 s | 120 px | Can't compete with crabs. Needs food dropped right beside it. |

Each pellet refills one creature's hunger by 60% of its maximum, never above full. When two creatures reach the same pellet, the first to touch it eats it.

## Food

- You can have up to **5 pellets** ready at once. A spent pellet comes back every **2 seconds**.
- A pellet takes **3 seconds** to sink from the surface to the floor. Only gobies can eat it while it sinks.
- A pellet that has landed rots after **10 seconds** on the floor and disappears.
- Clicking on a rock does nothing. Pellets only drop into open water.

## The pool

- One 1280 × 720 screen, seen from above. Rocks frame the edges, and two rocks break up the floor in the middle.
- Sinking is shown by scale and fade: a pellet starts large and bright at the surface, then shrinks and settles as it reaches the floor.
- Creatures start at fixed spawn points, spread so that each species has to be fed in a different part of the pool.

## Tide and run length

- A run lasts **90 seconds**. The tide bar at the top of the screen fills from left to right over that time.
- In the last 10 seconds, water starts washing in from the right edge as the tide returns.

## Screens and HUD

- **Pool screen:** the tide bar at the top; pellets ready at the bottom left, shown as 5 dots; a species row at the top right with each species' icon and living count. A species' icon flashes red while any of its members is below 25% hunger.
- **Results screen:** "The tide returns" or "The pool went quiet", the survivors of each species, and "Click to play again".

## Controls

| Action | Mouse and keyboard |
|---|---|
| Drop food | Left click |
| Restart run | R |
| Quit | Esc |

## Art and audio

- All art is drawn in code with Godot's `_draw()`: circles, polygons and lines in one shared palette. The repo holds no image files, so everything in it can be shared publicly.
- Palette: deep water `#1d4e5f`, shallow water `#3f8f9a`, rock `#5b5249`, goby `#f2c14e`, crab `#e0603a`, sea star `#c74b8b`, pellet `#f4ecd6`.
- The game has no sound.

## Tech

- Godot 4.7, GL Compatibility renderer, Windows export.
- Every tuning number in this document lives in data resources (`.tres`), not in code: one resource per species and one for the pool's rules. The game reads them when the run starts, so a change to the data changes the game without touching a script.
- Folders meet only through `game/contracts/`: the data resource shapes, scene paths, and an `Events` autoload whose signals carry food drops, meals, starvation, tide progress and the run's end.
