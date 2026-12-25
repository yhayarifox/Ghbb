#ifndef ff_gates_h
#define ff_gates_h

#ifdef __cplusplus
extern "C" {
#endif

// Installs inline protocol-report gates into the current UnityFramework image.
// Safe to call before the image is mapped: it simply returns.
void ff_gates_install(void);

#ifdef __cplusplus
}
#endif

#endif /* ff_gates_h */
