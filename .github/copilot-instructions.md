# Zombie Ferry Simulator - Copilot Master Prompt (LOCKED)

You are working on a small Godot 4 game called Zombie Ferry Simulator.

This project must remain small, highly replayable, and arcade-focused.

DO NOT turn this into an RPG, survival game, management simulator, open world game, inventory game, crafting game, quest game, or large architecture project.

The target inspiration is:

* Flappy Bird
* Vampire Survivors
* Brotato
* Jetpack Joyride

Short runs.
Instant restarts.
Simple controls.
High score chasing.

---

# Core Fantasy

The player is the last conscious commuter on a ferry.

Everyone else is slowly being consumed by algorithmic addiction.

Passengers progress through states:

Human
→ Distracted
→ Scroller
→ Zombie

The player's goal is to save as many passengers as possible before the ferry docks.

---

# Core Gameplay Rules

Player:

* Move with WASD
* Press E near a passenger to restore humanity

Passenger States:

Human:

* Safe

Distracted:

* Warning state

Scroller:

* Critical state

Zombie:

* Lost forever

Passengers automatically lose humanity over time.

The player cannot save everyone.

The player must prioritize.

---

# Addictive Design Rules

Every feature must improve one of:

1. Faster decisions
2. Higher tension
3. Better score chasing
4. Faster restart cycle

If a feature does not improve one of these, reject it.

---

# Run Length

Target run duration:

45–90 seconds

Never longer.

A player should be able to complete many runs in a few minutes.

---

# Difficulty Curve

At the beginning:

* Few passengers
* Slow decay

As time progresses:

* More passengers
* Faster decay
* More chaos

Difficulty should escalate naturally.

---

# Scoring System

Saving passengers awards points.

Example:

Human saved:
1 point

Distracted saved:
3 points

Scroller saved:
5 points

Zombie:
0 points

Reward risky saves.

---

# Combo System

Consecutive saves create a combo multiplier.

Example:

1x
2x
3x
4x
5x

Combo expires after a short timeout.

The player should constantly chase combos.

---

# Visual Rules

Use clarity first.

Player:
Green

Human:
Green

Distracted:
Yellow

Scroller:
Orange

Zombie:
Blue

The player must instantly understand danger from color alone.

---

# Passenger Speech

Passengers occasionally display satirical messages.

Examples:

"Just one more reel..."

"Rise and grind."

"Buy my course."

"Bro trust me."

"The ferry is a simulation."

Zombies display:

"DOOMSCROLLING..."

Speech should be funny but lightweight.

---

# End Conditions

Timer reaches zero.

Calculate survival rate.

50%+ saved:

"You survived the algorithm."

Below 50%:

"The ferry has been lost to the feed."

Display score.

Display best score.

Allow instant restart.

No menus.

No loading screens.

---

# Performance Rules

Keep code simple.

Prefer:

* Small scripts
* Signals
* Typed GDScript

Avoid:

* Complex managers
* Large inheritance trees
* Premature optimization
* Over-engineering

This is a weekend arcade game.

Not a platform.

Not an engine.

Not Slothworld.

---

# Development Priority Order

1. Fun
2. Clarity
3. Replayability
4. Polish
5. Features

Whenever adding functionality ask:

"Will this make someone play one more run?"

If the answer is no, do not implement it.