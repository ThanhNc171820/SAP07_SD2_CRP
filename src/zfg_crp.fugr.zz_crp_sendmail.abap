FUNCTION zz_crp_sendmail.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_REQUEST_ID) TYPE  ZZEL_REQ_ID
*"     VALUE(IV_REASON) TYPE  STRING OPTIONAL
*"     VALUE(IV_AGENT) TYPE  SYUNAME
*"     VALUE(IV_REQUESTER) TYPE  SYUNAME
*"     VALUE(IV_RESULT) TYPE  SWD_LINES-RETURNCODE
*"----------------------------------------------------------------------

  DATA: lv_subject       TYPE so_obj_des,
        lo_send_request  TYPE REF TO cl_bcs,
        lo_document      TYPE REF TO cl_document_bcs,
        lo_recipient     TYPE REF TO if_recipient_bcs,
        lx_bcs_exception TYPE REF TO cx_bcs,
        lt_soli          TYPE soli_tab,
        lv_html_string   TYPE string,
        lv_date          TYPE char10,
        lv_time          TYPE char8.

  " --- Biến cho UI động ---
  DATA: lv_header_bg    TYPE string, " Màu nền header
        lv_status_title TYPE string, " Tiêu đề to (Approved/Rejected...)
        lv_status_text  TYPE string, " Câu thông báo chi tiết
        lv_icon         TYPE string. " Icon trạng thái (tùy chọn)

  WRITE sy-datum TO lv_date.
  WRITE sy-uzeit TO lv_time.


  CASE iv_result.
    WHEN '0001'. " APPROVED (Màu Xanh Lá)
      lv_header_bg    = '#2e7d32'. " Green
      lv_status_title = 'Request Approved'.
      lv_status_text  = 'Congratulations! Your customer registration request has been <strong style="color:#2e7d32">approved</strong> successfully.'.
      lv_subject      = |Approved: { iv_request_id }|.

    WHEN '0002'. " REJECTED (Màu Đỏ)
      lv_header_bg    = '#d32f2f'. " Red
      lv_status_title = 'Request Rejected'.
      lv_status_text  = 'Your customer registration request has been <strong style="color:#d32f2f">rejected</strong>.'.
      lv_subject      = |Rejected: { iv_request_id }|.

    WHEN '0003'. " REWORK (Màu Cam)
      lv_header_bg    = '#f57c00'. " Orange
      lv_status_title = 'Return for Rework'.
      lv_status_text  = 'Your request needs to be revised. Please check the comments and <strong style="color:#f57c00">resubmit</strong>.'.
      lv_subject      = |Rework:  { iv_request_id }|.

    WHEN OTHERS.
      lv_header_bg    = '#607d8b'. " Grey
      lv_status_title = 'Request Processed'.
      lv_status_text  = 'Your request has been processed.'.
      lv_subject      = |Notification: Customer Registration Request { iv_request_id }|.
  ENDCASE.

  " 2. HTML
  lv_html_string =
    |<!DOCTYPE html><html><head><meta charset="UTF-8"></head>| &&
    |<body style="background-color: #f4f4f7; font-family: Arial, sans-serif;">| &&
    |  <table width="100%" cellpadding="0" cellspacing="0" style="padding: 20px;">| &&
    |    <tr><td align="center">| &&

    " --- Card Start ---
    |        <table width="600" cellpadding="0" cellspacing="0" style="background-color: #ffffff; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1);">| &&

            " --- Dynamic Header Color ---
    |          <tr><td style="background-color: { lv_header_bg }; padding: 20px; text-align: center;">| &&
    |              <h1 style="color: #ffffff; margin: 0; font-size: 24px;">{ lv_status_title }</h1>| &&
    |          </td></tr>| &&

            " --- Body ---
    |          <tr><td style="padding: 30px;">| &&
    |              <p style="font-size: 16px; color: #333;">Dear User,</p>| &&
    |              <p style="font-size: 16px; color: #555; line-height: 1.5;">{ lv_status_text }</p>| &&

                  " --- Detail Table ---
    |              <table width="100%" style="margin: 20px 0; border-collapse: collapse;">| &&
    |                <tr style="border-bottom: 1px solid #eee;"><td style="padding: 10px 0; color: #888;">Request ID:</td><td style="font-weight: bold;">{ iv_request_id }</td></tr>| &&
    |                <tr style="border-bottom: 1px solid #eee;"><td style="padding: 10px 0; color: #888;">Processed By:</td><td>{ iv_agent }</td></tr>| &&
    |                <tr style="border-bottom: 1px solid #eee;"><td style="padding: 10px 0; color: #888;">Date:</td><td>{ lv_date } { lv_time }</td></tr>|.

  " --- Reason/Comment ---
  IF iv_reason IS NOT INITIAL.
    lv_html_string = lv_html_string &&
      |                <tr><td style="padding: 15px 0; color: { lv_header_bg }; vertical-align: top;"><strong>Note/Reason:</strong></td>| &&
      |                    <td style="padding: 15px 0; color: { lv_header_bg }; background-color: #fafafa;">{ iv_reason }</td></tr>|.
  ENDIF.

  lv_html_string = lv_html_string &&
  |              </table>| &&
  |              <p style="font-size: 14px; color: #999;">Best regards,<br><strong>SAP Workflow System</strong></p>| &&
  |            </td></tr>| &&
  |        </table>| &&
  |    </td></tr></table></body></html>|.

  " 3. CONVERT & SEND
  lt_soli = cl_bcs_convert=>string_to_soli( iv_string = lv_html_string ).

  TRY.
      lo_send_request = cl_bcs=>create_persistent( ).
      lo_document = cl_document_bcs=>create_document( i_type = 'HTM' i_text = lt_soli i_subject = lv_subject ).
      lo_send_request->set_document( lo_document ).
      lo_recipient = cl_sapuser_bcs=>create( iv_requester ).
      lo_send_request->add_recipient( i_recipient = lo_recipient ).
      lo_send_request->set_send_immediately( abap_true ).
      lo_send_request->send( ).
      COMMIT WORK.
    CATCH cx_bcs INTO lx_bcs_exception.
      ROLLBACK WORK.
      RAISE EXCEPTION lx_bcs_exception.
  ENDTRY.
ENDFUNCTION.
