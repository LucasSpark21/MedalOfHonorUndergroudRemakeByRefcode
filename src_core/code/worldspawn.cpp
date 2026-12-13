/*QUAKED worldspawn (0 0 0) ? CINEMATIC

Only used for the world.

"soundtrack" the soundtrack to use on the map
"gravity"	 800 is default gravity
"skipthread" thread that is activated to skip this level (if cinematic)
"nextmap"    map to goto when player exits
"message"	 text to print at user logon
"script"	    script to run on start of map
"farplane_color" color to fade to when the far clip plane is on
"farplane_cull" whether or not the far plane should cull, default is yes
"farplane"   distance from the viewer that the far clip plane is
"ambientlight" ambient lighting to be applied to all entities
"ambient"    ambient lighting to be applied to all entities, use _color to specify color
"suncolor"   color (and intensity) of the sun. Full daylight would be "70 70 70"
"sundirection" direction of the sun in the level
"sundiffuse" fraction of the sunlight to make diffuse (default 1)
"sundiffusecolor" color of the diffuse sunlight. Uses the same value scale as suncolor.
"sunflarename" sets the flare to use for the sun (default is sun)
"sunflaredirection" allows you to specify a direction of the sun flare. Defaluts to using the direction specified for the sunlight.
"lightmapdensity" default lightmap density to be used for all surfaces
"overbright" forces on overbright lighting. "world" makes it only affect the world, "entities" makes it affect entity lighting, and "all" makes it affect both. Also, setting it to "none" forces all overbright lighting off.
"skyalpha"   initial value of the sky's alpha, defaults to 1
"vis_derived" whether or not the vis compiler derives additional vis info from the manual vis. default is 0. 0 means vis compile will be slower since manual vis data is added after auto vis data. 1 means vis is faster and lower runtime poly count, but erroneous no draw could result from incorrect manual vis data.
"ai_visiondistance" default vision distance for all ai, defaults to 2048
"northyaw" sets the yaw angle that is considered to be north

******************************************************************************/
