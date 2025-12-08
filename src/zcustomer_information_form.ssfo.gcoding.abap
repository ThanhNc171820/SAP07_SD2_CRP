DATA: ls_req TYPE zcust_bp_req_hdr,
      ls_cr  TYPE zcust_bp_stg_cr,
      ls_curr  TYPE UKMCRED_SGM0C,
      ls_gen TYPE zcust_bp_stg_gen.

"===========================================================
" 1) Lấy REQ_ID theo BP_NUMBER
"===========================================================
SELECT SINGLE *
  INTO ls_req
  FROM zcust_bp_req_hdr
 WHERE BP_NUMBER = iv_bp.

IF sy-subrc <> 0.
  MESSAGE 'BP Number not found in header table' TYPE 'E'.
ENDIF.

gv_reqid = ls_req-req_id.

"===========================================================
" 2) Lấy GEN + CR theo REQ_ID từ REQ_HDR
"===========================================================
SELECT SINGLE *
  INTO ls_gen
  FROM zcust_bp_stg_gen
 WHERE req_id = gv_reqid.

IF sy-subrc <> 0.
  MESSAGE 'GEN data not found for this REQ_ID' TYPE 'E'.
ENDIF.

gs_gen = ls_gen.

SELECT SINGLE *
  INTO ls_cr
  FROM zcust_bp_stg_cr
 WHERE req_id = gv_reqid.

IF sy-subrc <> 0.
  MESSAGE 'CR data not found for this REQ_ID' TYPE 'E'.
ENDIF.

gs_cr = ls_cr.

SELECT SINGLE *
  INTO ls_curr
  FROM UKMCRED_SGM0C
 WHERE CREDIT_SGMNT = gs_cr-segment.

IF sy-subrc <> 0.
  MESSAGE 'CR data not found for this REQ_ID' TYPE 'E'.
ENDIF.

gs_curr = ls_curr.
