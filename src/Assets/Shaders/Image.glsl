// Applies screen-space effects
uniform float outline_size;

bool sampleOffset(vec2 offset, vec2 coord, Image tex) 
{
    return Texel(tex, coord+offset).a > 0.0;
}

vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords)
{
    vec4 out_color = Texel(tex, texture_coords) * color;

    vec2 texel_size = 1.0 / vec2(textureSize(tex, 0));

    bool outlineL = sampleOffset(vec2(-outline_size,0) * texel_size, texture_coords, tex);
	bool outlineR = sampleOffset(vec2(outline_size,0) * texel_size, texture_coords, tex);
	bool outlineU = sampleOffset(vec2(0,-outline_size) * texel_size, texture_coords, tex);
	bool outlineD = sampleOffset(vec2(0,outline_size) * texel_size, texture_coords, tex);
    //bool outlineLU = sampleOffset(vec2(-outline_size,-outline_size) * texel_size, texture_coords, tex);
	//bool outlineRU = sampleOffset(vec2(outline_size,-outline_size) * texel_size, texture_coords, tex);
	//bool outlineLD = sampleOffset(vec2(-outline_size,outline_size) * texel_size, texture_coords, tex);
	//bool outlineRD = sampleOffset(vec2(outline_size,outline_size) * texel_size, texture_coords, tex);

	// Pretty simple logic here, just check if any neighbouring pixels arent in the outline, if one isnt, we draw the outline pixel
	bool neighbourHas = (outlineL || outlineR || outlineU || outlineD);// || (outlineLU || outlineRU || outlineRD || outlineLD);

    if (neighbourHas) {
        return vec4(0,0,0,1);
    } else {
        return vec4(0,0,0,0);
    }
}