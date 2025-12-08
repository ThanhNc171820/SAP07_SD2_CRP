class ZCL_FA25SAP07_ALV_HANDLER definition
  public
  final
  create public .

public section.
DATA last_dc_row TYPE i.

  methods HANDLE_TOOLBAR
    for event TOOLBAR of CL_GUI_ALV_GRID
    importing
      !E_OBJECT
      !E_INTERACTIVE .
  methods HANDLE_USER_COMMAND
    for event USER_COMMAND of CL_GUI_ALV_GRID
    importing
      !E_UCOMM
      !SENDER .
  methods HANDLE_DATA_CHANGED
    for event DATA_CHANGED of CL_GUI_ALV_GRID
    importing
      !ER_DATA_CHANGED
      !SENDER .
  methods HANDLE_DOUBLE_CLICK
    for event DOUBLE_CLICK of CL_GUI_ALV_GRID
    importing
      !E_ROW
      !E_COLUMN
      !SENDER .
protected section.
private section.
TYPES ty_t_toolbar TYPE STANDARD TABLE OF stb_button WITH DEFAULT KEY.
  methods ADD_TOOLBAR_BUTTON
    importing
      !IV_FUNCTION type UI_FUNC
      !IV_ICON type ICON_D
      !IV_TEXT type STRING
      !IV_QUICKINFO type STRING
    changing
      !CT_TOOLBAR type ty_t_toolbar .
ENDCLASS.



CLASS ZCL_FA25SAP07_ALV_HANDLER IMPLEMENTATION.


  METHOD add_toolbar_button.
    DATA ls_button TYPE stb_button.
    CLEAR ls_button.
    ls_button-function  = iv_function.
    ls_button-icon      = iv_icon.
    ls_button-text      = iv_text.
    ls_button-quickinfo = iv_quickinfo.
    APPEND ls_button TO ct_toolbar.
  ENDMETHOD.


  METHOD handle_data_changed.

  ENDMETHOD.


METHOD handle_toolbar.

  DATA ls_toolbar TYPE stb_button.

  "== Add separator
  CLEAR ls_toolbar.
  ls_toolbar-butn_type = 3. " separator
  APPEND ls_toolbar TO e_object->mt_toolbar.

  "== Add Check Row button
  CLEAR ls_toolbar.
  ls_toolbar-function  = 'CHK_ROW'.
  ls_toolbar-icon      = 'ICON_VIEW'.
  ls_toolbar-quickinfo = 'Check selected row'.
  ls_toolbar-text      = 'Check Row'.
  ls_toolbar-disabled  = ' '.
  APPEND ls_toolbar TO e_object->mt_toolbar.

ENDMETHOD.


METHOD handle_user_command.
  DATA gv_action TYPE char20.
  CASE e_ucomm.

    WHEN 'VIEWMODE'.
      gv_action = 'VIEWMODE'.

    WHEN 'ZFILTER'.
      gv_action = 'FILTER'.

    WHEN 'ZCLR_FILT'.
      gv_action = 'CLEAR'.

  ENDCASE.

ENDMETHOD.


METHOD handle_double_click.
ENDMETHOD.
ENDCLASS.
