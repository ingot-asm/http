# ============================================================================
#  Illuminate\Foundation\Http\Middleware  (x86-64 port of Middleware.arm64.s)
#  A middleware returns 0 to pass the request on, non-zero to short-circuit
#  (after having written a response).
# ============================================================================
.include "ingot.inc"

# `anvil down` creates storage/framework/down
FN _http_PreventRequestsDuringMaintenance
    ENTER
    LSTR rdi, "storage/framework/down"
    call _core_file_exists
    test rax, rax
    jz 1f
    mov edi, 503
    call _http_abort
    mov eax, 1
1:  LEAVE

# "/posts/" -> 301 "/posts"
#   rbx path, r12 path len, r13 len without the slash, r14 query, r15 query len,
#   [rsp] redirect buffer
FN _http_RedirectTrailingSlash
    ENTER 16
    TLDG rbx, T_req_path
    TLDG r12, T_req_path_len
    cmp r12, 2
    jb 8f
    lea r13, [r12 - 1]
    cmp byte ptr [rbx + r13], 47
    jne 8f
    TLDG r14, T_req_query
    TLDG r15, T_req_query_len
    lea rdi, [r12 + r15 + 2]
    call _core_arena_alloc
    test rax, rax
    jz 8f
    mov qword ptr [rsp], rax
    mov rdi, rax
    mov rsi, rbx
    mov rdx, r13
    call _core_mem_copy
    test r15, r15
    jz 1f
    mov byte ptr [rax], 63
    lea rdi, [rax + 1]
    mov rsi, r14
    mov rdx, r15
    call _core_mem_copy
1:  mov rdi, qword ptr [rsp]
    mov rsi, rax
    sub rsi, rdi
    mov edx, 301
    call _http_redirect
    mov eax, 1
    LEAVE
8:  xor eax, eax
    LEAVE

# int _http_middleware_run(group) — the group's middleware (MW_GLOBAL, MW_WEB:
# the middleware registry, sorted at boot) in order, until one answers the
# request itself (non-zero, returned)
#   rbx cursor  r12 group  r13 end
FN _http_middleware_run
    ENTER
    mov r12, rdi
    REG_BOUNDS rbx, r13, middleware
1:  cmp rbx, r13
    jae 8f
    cmp qword ptr [rbx + 16], r12
    jne 2f
    call qword ptr [rbx]
    test rax, rax
    jnz 9f                                  # short-circuited
2:  add rbx, REG_ENTRY
    jmp 1b
8:  xor eax, eax
9:  LEAVE

# HOOK_BOOT (Http/registry.s): the middleware registry in ascending order,
# then declaration order — sorted once, before any thread starts
FN _http_middleware_boot
    REG_BOUNDS rdi, rsi, middleware
    mov edx, REG_ENTRY
    mov ecx, 8                              # the order field
    jmp _core_reg_sort
