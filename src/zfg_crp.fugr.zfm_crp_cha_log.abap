FUNCTION zfm_crp_cha_log.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_REQ_ID) TYPE  ZEFA25_REQ_ID
*"     VALUE(IV_ACTION) TYPE  ZEFA25_ACTION
*"     VALUE(IV_USER) TYPE  SYUNAME
*"     VALUE(IV_MESSAGE) TYPE  ZEFA25_MESS
*"----------------------------------------------------------------------

  DATA: ls_log TYPE zcust_bp_cha_log.
  DATA: lv_max TYPE zefa25_seq_no.


  SELECT MAX( seqno ) INTO @lv_max
    FROM zcust_bp_cha_log
    WHERE req_id = @iv_req_id.

  IF sy-subrc <> 0 OR lv_max IS INITIAL.
    ls_log-seqno = 1.
  ELSE.
    ls_log-seqno = lv_max + 1.
  ENDIF.


  ls_log-req_id      = iv_req_id.
  ls_log-change_date = sy-datum.
  ls_log-change_time = sy-uzeit.
  ls_log-changed_by  = iv_user.
  ls_log-action      = iv_action.
  ls_log-message     = iv_message.
  ls_log-progname    = sy-repid.


  INSERT zcust_bp_cha_log FROM ls_log.


ENDFUNCTION.
