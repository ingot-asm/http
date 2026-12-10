// ============================================================================
//  Http's registrations (include/registry.inc; Middleware.<arch>.s).
// ============================================================================
.include "ingot.inc"

HOOK HOOK_BOOT, -90, _http_middleware_boot           /* sort the middleware registry by order (stable) */
