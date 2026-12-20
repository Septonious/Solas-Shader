float getCloudDepthScale() {
	#ifdef DISTANT_HORIZONS
		return 2.0 * dhFarPlane;
	#elif defined VOXY
		return 2.0 * max(far, vxRenderDistance * 16.0);
	#else
		return 2.0 * far;
	#endif
}
