#include "/lib/common.glsl"

layout (local_size_x = 8, local_size_y = 8, local_size_z = 8) in;

#if VOXEL_VOLUME_SIZE == 128
const ivec3 workGroups = ivec3(16, 8, 16);
#elif VOXEL_VOLUME_SIZE == 192
const ivec3 workGroups = ivec3(24, 12, 24);
#elif VOXEL_VOLUME_SIZE == 256
const ivec3 workGroups = ivec3(32, 16, 32);
#elif VOXEL_VOLUME_SIZE == 384
const ivec3 workGroups = ivec3(48, 24, 48);
#elif VOXEL_VOLUME_SIZE == 512
const ivec3 workGroups = ivec3(64, 32, 64);
#endif

uniform int frameCounter;

#ifdef OVERWORLD
uniform float wetness;
#endif

uniform usampler3D voxelSampler;
writeonly uniform image3D floodfill_img, floodfill_img_copy;
uniform sampler3D floodfillSampler, floodfillSamplerCopy;

uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;

uniform float frameTimeCounter;

vec3 getFloodfill(sampler3D image, ivec3 previousPos) {
	ivec3 size = textureSize(image, 0);
	if (any(lessThan(previousPos, ivec3(0))) || any(greaterThanEqual(previousPos, size))) return vec3(0.0);

	ivec3 upper = min(previousPos + 1, size - 1);
	ivec3 lower = max(previousPos - 1, 0);

	vec3 light = texelFetch(image, previousPos, 0).rgb;
		 light += texelFetch(image, ivec3(upper.x, previousPos.yz), 0).rgb;
		 light += texelFetch(image, ivec3(previousPos.x, upper.y, previousPos.z), 0).rgb;
		 light += texelFetch(image, ivec3(previousPos.xy, upper.z), 0).rgb;
		 light += texelFetch(image, ivec3(lower.x, previousPos.yz), 0).rgb;
		 light += texelFetch(image, ivec3(previousPos.x, lower.y, previousPos.z), 0).rgb;
		 light += texelFetch(image, ivec3(previousPos.xy, lower.z), 0).rgb;
	return light / 7.01;
}

//Includes//
#include "/lib/vx/blocklightColor.glsl"
#include "/lib/vx/voxelization.glsl"

//Program//
void main() {
	ivec3 pos = ivec3(gl_GlobalInvocationID);
	ivec3 previousPos = pos + ivec3(floor(cameraPosition)) - ivec3(floor(previousCameraPosition));
	uint voxel = texelFetch(voxelSampler, pos, 0).r;
	vec3 light = vec3(0.0);
	bool doFloodfill = voxel <= 1u || (voxel >= 200u && voxel <= 216u);

	if ((frameCounter & 1) == 0) {
		if (doFloodfill) {
			light = getFloodfill(floodfillSampler, previousPos);
		}
	} else {
		if (doFloodfill) {
			light = getFloodfill(floodfillSamplerCopy, previousPos);
		}
	}

	if (voxel >= 200u && voxel <= 216u) {
		vec3 tint = blocklightTintArray[min(voxel - 200u, blocklightTintArray.length() - 1u)];
		light *= pow(tint, vec3(FLOODFILL_RADIUS));
	}

	if (!doFloodfill && voxel < 200u) {
		vec3 color = getBlocklightColor(int(voxel) + 1);
		light = pow(color, vec3(FLOODFILL_RADIUS));

		#ifdef OVERWORLD
		if (voxel >= 34u && voxel <= 39u) {
			light *= 1.0 - wetness;
		}
		#endif
	}

	if ((frameCounter & 1) == 0) {
		imageStore(floodfill_img_copy, pos, vec4(light, voxel));
	} else {
		imageStore(floodfill_img, pos, vec4(light, voxel));
	}
}