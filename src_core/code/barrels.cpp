/*QUAKED func_barrel (0 0.25 0.5) ? INDESTRUCTABLE
Brush model barrel object
Bashing only makes thunk or gong sounds (depending on wether it's full or not)
Bullets and explosions effects are dependant apon the type of barrel.
"barreltype" sets the type of barrel that it is. Valid settings are:
   - "water" makes the barrel be filled with water.
      Always non-volitile. Only destroyed by explosion.
   - "oil" makes the barrel be filled with oil.
      Leakes oil when shot (not destroyed), shower of flames when exploded.
   - "gas" makes the barrel be filled with gas.
      A few bullet hits will make it explode.
	  Explosions will also make it explode.
   - "empty" makes the barrel completely empty.
      Does nothing special at all. It's just a poor empty barrel. aww :(
******************************************************************************/
