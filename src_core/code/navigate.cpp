/*QUAKED info_pathnode (1 0 1) (-16 -16 0) (16 16 32) DONT_LINK DUCK COVER CONCEALMENT CORNER_LEFT CORNER_RIGHT SNIPER CRATE

DONT_LINK marks the node as not linking into navigation.

DUCK marks the node as a good place to crouch at during weapon fire.

COVER marks the node as a good place to hide at during weapon fire.

CONCEALMENT marks the node as a cover node that doesn't get sight checked; use for foliage and combat locations.

CORNER_LEFT marks the node as a place to fire around a corner to the left; cannot also be CRATE

CORNER_RIGHT marks the node as a place to fire around a corner to the right; cannot also be CRATE

SNIPER marks the node as a sniper node. Actor will move to the sniper node to target the enemy if directly running towards the enemy is inconvenient.

CRATE marks the node as a place to stand up and fire over; should always be used with DUCK

corner behaviors should have their origin 16 units from the wall and 16 units from the appropriate corner.
******************************************************************************/
