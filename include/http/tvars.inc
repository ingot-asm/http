// ============================================================================
//  http/tvars.inc — per-thread state of Http: the request and its response.
//  TVAR name, size[, align]: one copy per thread at context + T<name> (zero at
//  thread start). The build merges the selected modules' files, in layer
//  order, into build/<target>/tvars.inc (tools/modules.sh): scalars (no
//  align argument) first, so TLDG/TSTG reach them, then the arrays.
//  Line-start // comments and trailing /* */ comments only.
// ============================================================================
TVAR _req_buf, 8
TVAR _req_total, 8
TVAR _req_hdr_end, 8
TVAR _req_method, 8
TVAR _req_method_len, 8
TVAR _req_path, 8
TVAR _req_path_len, 8
TVAR _req_query, 8
TVAR _req_query_len, 8
TVAR _req_body, 8
TVAR _req_body_len, 8
TVAR _req_is_head, 8
TVAR _res_status, 8
TVAR _res_len, 8
TVAR _res_buf, 8
TVAR _res_cap, 8
TVAR _res_ctype, 8
TVAR _res_loc, 8
TVAR _res_loc_len, 8
TVAR _res_extra_len, 8
TVAR _res_extra, 2048, 16
TVAR _res_hdr, 8192, 16
