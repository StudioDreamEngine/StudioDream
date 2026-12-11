local sh = { }
local lib = _3DreamEngine

sh.type = "light"

function sh:constructDefinesGlobal(dream)
	return self:constructDefinesGlobalCommon(dream)
end

function sh:constructDefinesGlobalCommon(dream)
	return [[
	float sampleShadowSun(vec3 vertexPos, mat4 proj, Image tex, vec3 normal, vec3 lightDir, vec2 offset) {
		vec4 vertexShadowClipSpace = (proj * vec4(vertexPos, 1.0)) + vec4(offset, 0, 0);
		vec3 vertexShadowSpace = vertexShadowClipSpace.xyz / vertexShadowClipSpace.w;

		// for now, anything outside of the shadow space is ignored
		if (vertexShadowSpace.x > 1.0 || vertexShadowSpace.x < -1.0 || vertexShadowSpace.y > 1.0 || vertexShadowSpace.y < -1.0) {
			return 1.0;
		}

		vec2 shadowUV = vertexShadowSpace.xy * 0.5 + 0.5;
		shadowUV = vec2(shadowUV.x, 1.0-shadowUV.y);

		float textureShadowDepth = Texel(tex, shadowUV).r;
		float vertexShadowDepth = vertexShadowSpace.z - 0.0002;

		return step(vertexShadowDepth, textureShadowDepth);
	}
	]]
end

function sh:constructDefines(ID)
	return ([[
	//uniform vec3 ss_pos_#ID#;
	
	uniform mat4 ss_proj_#ID#;
	
	uniform Image ss_tex_#ID#;
	
	uniform vec3 ss_vec_#ID#;
	uniform vec3 ss_color_#ID#;
	]]):gsub("#ID#", ID)
end

function sh:constructPixelGlobal(dream)
end

function sh:constructPixel(ID)
	return ([[
	float shadow = 0.5f;
	float normalBias = dot(normal, ss_vec_#ID#);
	
	float blur_size = 1.0f;
	float resolution = 1024.0f;
	float samples = 0.0f;
	vec4 blur_result = vec4(0.0);

	for (float x = -blur_size; x <= blur_size; x++) {
		for (float y = -blur_size; y <= blur_size; y++) {
			samples++;

			float resultShadow = sampleShadowSun(vertexPos, ss_proj_#ID#, ss_tex_#ID#, normal, ss_vec_#ID#, vec2(x,y)/resolution);

			// Temporary bias hack, needs improvement
			if (normalBias < 0.0 && resultShadow > 0.0) {
				resultShadow = 0.0;
			}

			shadow += resultShadow;
		}
	}

	shadow /= samples;
	shadow /= 1.5; // Normalize shadows from base brightness

	vec3 lightColor = ss_color_#ID# * shadow;
		
	light += getLight(lightColor, viewVec, ss_vec_#ID#, normal, albedo, roughness, metallic);
	]]):gsub("#ID#", ID)
end

function sh:sendGlobalUniforms(shaderObject)
	local shader = shaderObject.shader
end

function sh:sendUniforms(shaderObject, light, ID)
	local shader = shaderObject.shader
	
	if light.shadow.canvas then
		--shader:send("ss_pos_" .. ID, light.shadow.camera.position)
		shader:send("ss_proj_" .. ID, light.shadow.camera.transformProj)
		shader:send("ss_tex_" .. ID, light.shadow.canvas)
	end

	shader:send("ss_color_" .. ID, light.color * light.brightness)
		
	if shader:hasUniform("ss_vec_" .. ID) then
		shader:send("ss_vec_" .. ID, light.direction)
	end
end

return sh