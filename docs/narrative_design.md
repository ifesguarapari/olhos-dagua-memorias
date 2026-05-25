# Narrative Design

## Core Premise

Conceição returns to memories of childhood in a poor rural town in Minas Gerais. The
central question is intimate and unresolved: what color were her mother's eyes?
Each chapter asks Conceição to approach that memory through hunger, rain, work,
affection, racism, spiritual inheritance, and the fragile ways a child survives.

The game treats memory as a living place. Rooms distort when Conceição is hungry.
Rain softens hard edges. Rivers carry the voices of women who endured before
her. Clouds become animals because children often transform lack into play.

## Chapter Structure

1. **Rain in the Fragile House**
   - Map: wooden house, kitchen, muddy yard
   - Theme: hunger held beside tenderness
   - Quest: find traces of the mother's eyes without forcing the memory
   - Transition: rain gathers into a tear-shaped memory shard

2. **Cloud Animals Above the Dirt Road**
   - Map: rural road, dry field, small village edge
   - Theme: childhood imagination as survival
   - Quest: sketch cloud animals with charcoal
   - Transition: clouds fold into a river mist

3. **The Empty Pan Sings**
   - Map: kitchen memory dreamscape
   - Theme: poverty, shame, care, and improvised abundance
   - Quest: gather humble items to make a symbolic meal
   - Transition: the pan fills with rainwater, not food

4. **Station of Departures**
   - Map: abandoned train station
   - Theme: leaving, racism, work, and what migration costs
   - Quest: recover ticket stubs and overheard fragments
   - Transition: train steam becomes a line of clouds

5. **River of Golden Tears**
   - Map: spiritual river inspired by Oxum symbolism
   - Theme: Black womanhood, beauty, ancestry, and protection
   - Quest: return a river stone and speak gently to the younger self
   - Transition: river reflection becomes the mother's face, then Conceição's

6. **Daughter at the Window**
   - Map: present-day bedroom and rain-lit window
   - Theme: generational memory and chosen tenderness
   - Quest: answer the daughter's question without hiding hunger or pain
   - Transition: tears become rain, rain becomes inheritance

## Emotional Progression System

The emotional state is stored in `GameState` and affects visuals, stamina, and
dialogue:

- `hunger`: increases fatigue and changes some dialogue lines to a sharper,
  more fragile tone.
- `stamina`: falls while walking and recovers through gentle interactions.
- `rain_level`: controls rain intensity, scene mood, and transitions.
- `warmth`: rises through affectionate choices, family objects, and memory care.
- `clarity`: rises when fragments are found and distorted memories are named.
- `ache`: rises when Conceição avoids painful truth or enters harsh environments.
- `tone`: current narration color, such as `seeking`, `hungry`, `tender`,
  `ashamed`, `river`, or `resolved`.

Choices do not create good/bad branches. They decide how Conceição remembers:
directly, protectively, angrily, spiritually, or through silence.

## Environmental Interactions

- Empty pans echo when touched and unlock hunger-themed narration.
- A leaking roof increases rain and exposes a memory fragment.
- A charcoal pencil lets Conceição draw imagined cloud animals.
- Improvised toys restore stamina and reveal sister dialogue.
- A river stone unlocks a spiritual transition.
- Train ticket stubs open memory fragments about departure and work.
- The old bedroom mirror distorts until enough clarity is gathered.

## Scene Transitions

Transitions are symbolic rather than mechanical:

- Rain to tears: painful recall.
- Tears to river: spiritual protection and ancestral continuity.
- River to clouds: childhood imagination.
- Clouds to smoke: departure and labor.
- Smoke to rain: return to the present.

## Audio Direction

The prototype references audio stems as data keys rather than shipping audio:

- Soft rural ambience, distant insects, mud, and wood creaks
- Rain layers that intensify with `rain_level`
- Quiet piano, strings, and Brazilian-inspired percussion textures
- Melancholic but hopeful themes with long pauses

Suggested buses: `Music`, `Rain`, `Ambience`, `UI`, `VoiceTexture`.
