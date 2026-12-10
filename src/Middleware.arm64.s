// ============================================================================
//  Illuminate\Foundation\Http\Middleware
//  A middleware returns 0 to pass the request on, non-zero to short-circuit
//  (after having written a response).
// ============================================================================
.include "ingot.inc"

// `anvil down` creates storage/framework/down
FN _http_PreventRequestsDuringMaintenance
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    LSTR x0, "storage/framework/down"
    bl _core_file_exists
    cbz x0, 1f
    mov x0, #503
    bl _http_abort
    mov x0, #1
1:  ldp x29, x30, [sp], #16
    ret

// "/posts/" -> 301 "/posts"
FN _http_RedirectTrailingSlash
    ENTER
    TLDG x19, T_req_path
    TLDG x20, T_req_path_len
    cmp x20, #2
    b.lo 8f
    sub x21, x20, #1
    ldrb w9, [x19, x21]
    cmp w9, #47
    b.ne 8f
    TLDG x22, T_req_query
    TLDG x23, T_req_query_len
    add x0, x20, x23
    add x0, x0, #2
    bl _core_arena_alloc
    cbz x0, 8f
    mov x24, x0
    mov x1, x19
    mov x2, x21
    bl _core_mem_copy
    cbz x23, 1f
    mov w9, #63
    strb w9, [x0], #1
    mov x1, x22
    mov x2, x23
    bl _core_mem_copy
1:  sub x1, x0, x24
    mov x0, x24
    mov x2, #301
    bl _http_redirect
    mov x0, #1
    LEAVE
8:  mov x0, #0
    LEAVE

// int _http_middleware_run(group) — the group's middleware (MW_GLOBAL, MW_WEB:
// the middleware registry, sorted at boot) in order, until one answers the
// request itself (non-zero, returned)
//   x19 cursor  x20 group  x21 end
FN _http_middleware_run
    ENTER
    mov x20, x0
    REG_BOUNDS x19, x21, middleware
1:  cmp x19, x21
    b.hs 8f
    ldr x9, [x19, #16]
    cmp x9, x20
    b.ne 2f
    ldr x9, [x19]
    blr x9
    cbnz x0, 9f                     // short-circuited
2:  add x19, x19, #REG_ENTRY
    b 1b
8:  mov x0, #0
9:  LEAVE

// HOOK_BOOT (Http/registry.s): the middleware registry in ascending order,
// then declaration order — sorted once, before any thread starts
FN _http_middleware_boot
    REG_BOUNDS x0, x1, middleware
    mov x2, #REG_ENTRY
    mov x3, #8                      // the order field
    b _core_reg_sort
