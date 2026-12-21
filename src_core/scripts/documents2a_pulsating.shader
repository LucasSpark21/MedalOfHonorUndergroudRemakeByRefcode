// Pulsating variants of the documents2a.tik surfaces (envelope, book1, book2, document1)
// Pattern copied from the game's own pulsating_* shaders (see scripts/items.shader,
// e.g. pulsating_radiobomb_pickup): keep the normal textured pass, then add an
// additive "pulse.tga" layer whose brightness oscillates via rgbGen wave sin.

pulsating_envelope
{
	qer_editorimage textures/models/items/envelope.tga
	{
		map textures/models/items/envelope.tga
		rgbGen lightingSpherical
	}
	{ // pulsating layer
		map textures/models/items/pulse.tga
		blendFunc GL_SRC_ALPHA GL_ONE // this is an additive blend that uses alpha
		rgbGen wave sin 0.25 0.25 0 0.75
		alphaGen distFade 1024 512 // this makes the pulsating fade when you go away from it
	}
}

pulsating_book1
{
	qer_editorimage textures/models/items/book1.tga
	{
		map textures/models/items/book1.tga
		rgbGen lightingSpherical
	}
	{ // pulsating layer
		map textures/models/items/pulse.tga
		blendFunc GL_SRC_ALPHA GL_ONE
		rgbGen wave sin 0.25 0.25 0 0.75
		alphaGen distFade 1024 512
	}
}

pulsating_book2
{
	qer_editorimage textures/models/items/book2.tga
	{
		map textures/models/items/book2.tga
		rgbGen lightingSpherical
	}
	{ // pulsating layer
		map textures/models/items/pulse.tga
		blendFunc GL_SRC_ALPHA GL_ONE
		rgbGen wave sin 0.25 0.25 0 0.75
		alphaGen distFade 1024 512
	}
}

pulsating_document1
{
	qer_editorimage textures/models/items/doc1.tga
	{
		map textures/models/items/doc1.tga
		rgbGen lightingSpherical
	}
	{ // pulsating layer
		map textures/models/items/pulse.tga
		blendFunc GL_SRC_ALPHA GL_ONE
		rgbGen wave sin 0.25 0.25 0 0.75
		alphaGen distFade 1024 512
	}
}
