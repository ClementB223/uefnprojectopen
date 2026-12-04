# From Blender to UEFN: importing your own models

I build creatures, buildings and props in Blender **by script** (Python, run in background mode) and import them into
UEFN by script. Notes on what goes wrong and how to avoid it.

## Export

- **OBJ in centimeters** worked more reliably than FBX for me (FBX came in at the wrong scale).
- Decide the **forward axis** once (e.g. models face -Y) and write it down: in Verse you will add a fixed yaw offset.
- Put the **pivot** where it makes sense in game: hinge points for animated parts (legs, wings, head), the floor center
  for props.
- Check the **normals**: faces inverted in Blender become invisible in UEFN (backface culling). A two-sided material
  hides the problem but costs more.
- Remove hidden faces and merge coplanar faces before export: fewer triangles for free.

## Budgets

- A few thousand triangles per creature (more for a hero model), less for props repeated many times.
- **One shared palette / atlas texture** for many models (1024x512 is plenty) instead of one texture per model.
- Variants (gold, rainbow, lava...) as **material instances** on the same mesh, not as new textures.

## Import settings

- **Nanite and automatic LODs deform blocky models** (boxes lose their edges): disable Nanite and remove the generated
  LODs for low-poly / voxel styles.
- Pixel / voxel textures: filter `Nearest`, but keep mips `FromTextureGroup` (see
  [validation errors](../07-debugging-and-performance/validation-errors.md)).
- Extra materials coming with the import (default material slots) can be refused at validation: clean them up.
- After a failed import, asset names can stay blocked: import under a new name.

## Placing by script

- Keep one script per area that **deletes what it created** (by label prefix) and places everything again: the level
  can be rebuilt at any time and the layout lives in code.
- After placing, **capture the viewport** and look at it. Things are often rotated, mirrored or floating.
- Flat panels (signs, titles): a plane with a known normal + a two-sided material. Note which yaw makes it readable from
  which side; at the opposite yaw the text is mirrored.

## Billboards (labels facing the camera)

Floating labels above creatures: a quad + a material using **World Position Offset** to face the camera. Put many labels
in **one atlas** (one texture, one material instance, one mesh per cell via UVs) rather than one texture per label.
