#define GBUFFERS_SKYTEXTURED

// Settings //
#include "/lib/common.glsl"

#ifdef FSH

// VSH Data //
in vec4 color;
in vec2 texCoord;

// Uniforms //
uniform int renderStage;
uniform sampler2D gtexture;

// Main //
void main() {
	#if defined MC_RENDER_STAGE_SUN && defined MC_RENDER_STAGE_MOON
	if (renderStage != MC_RENDER_STAGE_SUN && renderStage != MC_RENDER_STAGE_MOON) discard;
	#endif

	/* DRAWBUFFERS:3 */
	gl_FragData[0] = texture2D(gtexture, texCoord) * color;
}

#endif

//**//**//**//**//**//**//**//**//**//**//**//**//**//**//

#ifdef VSH

// VSH Data //
out vec4 color;
out vec2 texCoord;

// Main //
void main() {
	texCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	color = gl_Color;

	gl_Position = ftransform();
}

#endif
