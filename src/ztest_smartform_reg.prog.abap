*&---------------------------------------------------------------------*
*& Report ZTEST_SMARTFORM_REG
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZTEST_SMARTFORM_REG.

DATA: lv_fm TYPE rs38l_fnam.

" 1. Lấy tên function module của SmartForm
CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
  EXPORTING
    formname = 'ZCUSTOMER_REGISTRATION_FORM'    " Tên SmartForm của bạn
  IMPORTING
    fm_name  = lv_fm.

IF lv_fm IS INITIAL.
  MESSAGE 'SmartForm not activated or name incorrect' TYPE 'E'.
ENDIF.

" 2. Gọi SmartForm để hiển thị PDF
CALL FUNCTION lv_fm.
