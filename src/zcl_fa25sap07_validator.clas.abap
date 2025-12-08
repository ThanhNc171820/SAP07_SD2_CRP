class ZCL_FA25SAP07_VALIDATOR definition
  public
  final
  create public .

public section.

  types:
    BEGIN OF ty_error,
             reqid    TYPE zefa25_req_id,
             field    TYPE fieldname,
             message  TYPE string,
           END OF ty_error .
  types:
    ty_error_tab TYPE STANDARD TABLE OF ty_error WITH DEFAULT KEY .
  types:
    ty_field TYPE STANDARD TABLE OF fieldname .

  class-data:
    gt_error TYPE STANDARD TABLE OF ty_error WITH DEFAULT KEY .

  class-methods CHECK_LENGTH
    importing
      !IV_FIELD type FIELDNAME
      !IV_VALUE type STRING
      !IV_MAXLEN type I optional
      !IV_REQID type ZEFA25_REQ_ID optional
      !IV_LINE type I optional .
  class-methods CHECK_DOMAIN
    importing
      !IV_FIELD type FIELDNAME
      !IV_VALUE type STRING
      !IV_REQID type ZEFA25_REQ_ID
      !IV_LINE type I
      !IV_TABNAME type TABNAME .
  class-methods CHECK_SPECIAL
    importing
      !IV_FIELD type FIELDNAME
      !IV_VALUE type STRING
      !IV_REQID type ZEFA25_REQ_ID optional
      !IV_LINE type I optional .
  class-methods ADD_ERROR
    importing
      !IV_REQID type ZEFA25_REQ_ID optional
      !IV_FIELD type FIELDNAME
      !IV_MSG type STRING .
  class-methods ADD_ERROR_MULTI
    importing
      !IV_REQID type ZEFA25_REQ_ID
      !IT_FIELDS type TY_FIELD
      !IV_MSG type STRING .
  class-methods GET_ERRORS
    returning
      value(RT_ERRORS) type TY_ERROR_TAB .
  class-methods CHECK_REQUIRED
    importing
      !IV_FIELD type FIELDNAME
      !IV_VALUE type STRING
      !IV_REQID type ZEFA25_REQ_ID
      !IV_LINE type I .
  class-methods CHECK_DATE
    importing
      !IV_FIELD type FIELDNAME
      !IV_VALUE type STRING
      !IV_REQID type ZEFA25_REQ_ID
      !IV_LINE type I .
protected section.
private section.
ENDCLASS.



CLASS ZCL_FA25SAP07_VALIDATOR IMPLEMENTATION.


  method ADD_ERROR.
    APPEND VALUE #( reqid   = iv_reqid
                    field   = iv_field
                    message = iv_msg )
           TO zcl_fa25sap07_validator=>gt_error.
  endmethod.


  method CHECK_DOMAIN.
    DATA: lt_dfies   TYPE STANDARD TABLE OF dfies,
          ls_dfies   TYPE dfies,
          lt_dd07v   TYPE STANDARD TABLE OF dd07v,
          lv_domname TYPE domname,
          lv_tab     TYPE tabname,
          lv_field   TYPE fieldname,
          lv_section TYPE string.

    "======================================================================"
    " 3️⃣ Custom logic đặc biệt (không dựa vào domain)
    "======================================================================"

    "=== BP_TYPE chỉ cho phép 1,2,3 ===
    IF iv_field = 'BP_TYPE'.
      IF iv_value <> '1' AND iv_value <> '2' AND iv_value <> '3'.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid BP Type "{ iv_value }". Allowed: 1=Person, 2=Organization, 3=Group.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== GROUPING phải tồn tại trong TBD001 ===
    IF iv_field = 'GROUPING'.
      SELECT SINGLE bu_group FROM tbd001
        WHERE bu_group = @iv_value
        INTO @DATA(lv_grp).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid Grouping "{ iv_value }" not found in TBD001.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== POST_CODE phải tồn tại trong ADRC ===
    IF iv_field = 'POST_CODE'.
      SELECT SINGLE post_code1 FROM adrc
        WHERE post_code1 = @iv_value
        INTO @DATA(lv_post).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid Postal Code "{ iv_value }" not found in ADRC.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== COUNTRY phải tồn tại trong T005 ===
    IF iv_field = 'COUNTRY'.
      SELECT SINGLE land1 FROM t005
        WHERE land1 = @iv_value
        INTO @DATA(lv_country).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid Country Code "{ iv_value }" not found in T005.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== REGION phải hợp lệ trong T005S (phụ thuộc Country) ===
    IF iv_field = 'REGION'.
      " ⚠️ TODO: Future improvement – check relationship Country/Region (T005S)
      SELECT SINGLE bland FROM t005s
        WHERE bland = @iv_value
        INTO @DATA(lv_region).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid Region Code "{ iv_value }" not found in T005S.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== LANGUAGE KEY phải tồn tại trong T002 ===
    IF iv_field = 'LANGU'.
      SELECT SINGLE spras FROM t002
        WHERE spras = @iv_value
        INTO @DATA(lv_langu).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid Language Key "{ iv_value }" not found in T002.| ).
      ENDIF.
      RETURN.
    ENDIF.


    "=== Company Code ===
    IF iv_field = 'BUKRS'.
      SELECT SINGLE bukrs FROM t001 WHERE bukrs = @iv_value INTO @DATA(lv_bukrs).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid iv_field = iv_field
          iv_msg = |Invalid Company Code "{ iv_value }" not found in T001.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== Sales Org / Dist.Channel / Division ===
    IF iv_field = 'VKORG'.
      SELECT SINGLE vkorg FROM tvko WHERE vkorg = @iv_value INTO @DATA(lv_vkorg).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid iv_field = iv_field
          iv_msg = |Invalid Sales Organization "{ iv_value }" not found in TVKO.| ).
      ENDIF.
      RETURN.
    ENDIF.

    IF iv_field = 'VTWEG'.
      SELECT SINGLE vtweg FROM tvtw WHERE vtweg = @iv_value INTO @DATA(lv_vtweg).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid iv_field = iv_field
          iv_msg = |Invalid Distribution Channel "{ iv_value }" not found in TVTW.| ).
      ENDIF.
      RETURN.
    ENDIF.

    IF iv_field = 'SPART'.
      SELECT SINGLE spart FROM tspa WHERE spart = @iv_value INTO @DATA(lv_spart).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid iv_field = iv_field
          iv_msg = |Invalid Division "{ iv_value }" not found in TSPA.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== Sales Office ===
    IF iv_field = 'VKBUR'.
      SELECT SINGLE vkbur FROM tvbur WHERE vkbur = @iv_value INTO @DATA(lv_vkbur).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid iv_field = iv_field
          iv_msg = |Invalid Sales Office "{ iv_value }" not found in TVBUR.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== Delivering Priority ===
    IF iv_field = 'LPRIO'.

      IF strlen( iv_value ) <> 2.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Delivery Priority "{ iv_value }" must be 2 digits (e.g., 01, 02).| ).
        RETURN.
      ENDIF.

      SELECT SINGLE lprio
        FROM tprio
        WHERE lprio = @iv_value
        INTO @DATA(lv_lprio).

      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid Delivery Priority "{ iv_value }" not found in TPRIO.| ).
      ENDIF.

      RETURN.
    ENDIF.

    "=== Delivering Plant ===
    IF iv_field = 'VWERK'.
      SELECT SINGLE werks
        FROM tvswz
        WHERE werks = @iv_value
        INTO @DATA(lv_werk).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg = |Invalid Delivering Plant "{ iv_value }" not found in TVSWZ (not assigned to any Sales Area).| ).
        RETURN.
      ENDIF.

      SELECT SINGLE land1
        FROM t001w
        INTO @DATA(lv_land1)
        WHERE werks = @iv_value.
      IF sy-subrc <> 0 OR lv_land1 IS INITIAL.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Delivering Plant "{ iv_value }" has no country (T001W-LAND1).| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== Incoterms ===
    IF iv_field = 'INCO1'.
      SELECT SINGLE inco1 FROM tinct WHERE inco1 = @iv_value INTO @DATA(lv_inco1).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid iv_field = iv_field
          iv_msg = |Invalid Incoterms "{ iv_value }" not found in TINCT.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== Departure Country ===
    IF iv_field = 'ALAND'.
      SELECT SINGLE land1 FROM t005 WHERE land1 = @iv_value INTO @DATA(lv_aland).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid iv_field = iv_field
          iv_msg = |Invalid Country Code "{ iv_value }" not found in T005.| ).
      ENDIF.
      RETURN.
    ENDIF.

    "=== Terms of payment ===
    IF iv_field = 'ZTERM'.
      SELECT SINGLE zterm from t052 where zterm = @iv_value INTO @DATA(lv_zterm).
        IF sy-subrc <> 0.
          zcl_fa25sap07_validator=>add_error(
            iv_reqid = iv_reqid iv_field = iv_field
            iv_msg = |Invalid Terms of Payment "{ iv_value }" not found in T052.| ).
        ENDIF.

    ENDIF.

    "=== Partial Delivery ===
    IF iv_field = 'KZTLF'.
      SELECT SINGLE domvalue_l
        FROM dd07v
        WHERE domname    = 'KZTLF'
          AND ddlanguage = @sy-langu
        INTO @DATA(lt_fix).
      IF sy-subrc <> 0.
        zcl_fa25sap07_validator=>add_error(
          iv_reqid = iv_reqid
          iv_field = iv_field
          iv_msg   = |Invalid Partial Delivery flag "{ iv_value }" (allowed A/B/C/D only).| ).
      ENDIF.

      RETURN.
    ENDIF.

    "=== CREDIT-SPECIFIC VALIDATIONS =======================================

    " For UKM Credit Rule Tables
    IF iv_field = 'LIMIT_RULE'.
      SELECT SINGLE limit_rule FROM ukm_limit_rules
        WHERE limit_rule = @iv_value
        INTO @DATA(lv_limit_rule).
      IF sy-subrc <> 0.
        add_error( iv_reqid = iv_reqid iv_field = iv_field
                   iv_msg = |Limit Rule { iv_value } is invalid (not in UKM_LIMIT_RULES).| ).
      ENDIF.
      RETURN.
    ENDIF.

    IF iv_field = 'CHECK_RULE'.
      SELECT SINGLE check_rule FROM ukm_chck_rule
        WHERE check_rule = @iv_value
        INTO @DATA(lv_check_rule).
      IF sy-subrc <> 0.
        add_error( iv_reqid = iv_reqid iv_field = iv_field
                   iv_msg = |Check Rule { iv_value } is invalid (not in UKM_CHCK_RULE).| ).
      ENDIF.
      RETURN.
    ENDIF.

    IF iv_field = 'CREDIT_GROUP'.
      SELECT SINGLE cred_group FROM ukm_cust_grp
        WHERE cred_group = @iv_value
        INTO @DATA(lv_group).
      IF sy-subrc <> 0.
        add_error( iv_reqid = iv_reqid iv_field = iv_field
                   iv_msg = |Credit Group { iv_value } not found in UKM_CUST_GRP.| ).
      ENDIF.
      RETURN.
    ENDIF.

    IF iv_field = 'SEGMENT'.
      SELECT SINGLE CREDIT_SGMNT FROM UKM_CRLT_RULE
        WHERE CREDIT_SGMNT = @iv_value
        INTO @DATA(lv_segment).
      IF sy-subrc <> 0.
        add_error( iv_reqid = iv_reqid iv_field = iv_field
                   iv_msg = |Credit Segemnt { iv_value } not found in UKM_CRLT_RULE.| ).
      ENDIF.
      RETURN.
    ENDIF.

    IF iv_field = 'BLOCK_REASON'.
      IF strlen( iv_value ) > 2.
        add_error( iv_reqid = iv_reqid iv_field = iv_field
                   iv_msg = |Block Reason must be 2 characters (domain UKM_BLOCK_REASON).| ).
      ENDIF.
      RETURN.
    ENDIF.

    "======================================================================"
    " 4️⃣ Nếu không thuộc các trường đặc biệt, thực hiện check domain thông thường
    "======================================================================"
    CALL FUNCTION 'DDIF_FIELDINFO_GET'
      EXPORTING
        tabname   = lv_tab
        langu     = sy-langu
        all_types = 'X'
      TABLES
        dfies_tab = lt_dfies
      EXCEPTIONS
        OTHERS    = 1.

    READ TABLE lt_dfies INTO ls_dfies WITH KEY fieldname = lv_field.
    IF sy-subrc <> 0 OR ls_dfies-domname IS INITIAL.
      RETURN.
    ENDIF.

    lv_domname = ls_dfies-domname.

    SELECT DISTINCT domvalue_l
      FROM dd07v
      WHERE domname    = @lv_domname
        AND domvalue_l IS NOT INITIAL
      INTO TABLE @lt_dd07v.

    READ TABLE lt_dd07v WITH KEY domvalue_l = iv_value TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      zcl_fa25sap07_validator=>add_error(
        iv_reqid = iv_reqid
        iv_field = iv_field
        iv_msg   = |Invalid value "{ iv_value }" for field { iv_field } ({ lv_domname }).| ).
    ENDIF.
  endmethod.


  method CHECK_LENGTH.
    IF strlen( iv_value ) > iv_maxlen.
      zcl_fa25sap07_validator=>add_error(
        iv_reqid = iv_reqid
        iv_field = iv_field
        iv_msg   = |Field { iv_field } length exceeds { iv_maxlen }.| ).
    ENDIF.
  endmethod.


METHOD check_special.

  DATA lv_value TYPE string.
  lv_value = iv_value.

  "-----------------------------------------------
  " 0) Empty values are allowed (NOT required)
  "-----------------------------------------------
  IF lv_value IS INITIAL.
    RETURN.
  ENDIF.

  "-----------------------------------------------
  " 1) EMAIL VALIDATION
  "-----------------------------------------------
  IF iv_field = 'EMAIL'.

    FIND REGEX '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
         IN lv_value MATCH COUNT DATA(lv_cnt_email).

    IF lv_cnt_email = 0.
      add_error(
        iv_reqid = iv_reqid
        iv_field = iv_field
        iv_msg   = |Invalid email format.| ).
    ENDIF.

    RETURN.
  ENDIF.

  "-----------------------------------------------
  " 2) PHONE-TYPE FIELDS
  "-----------------------------------------------
  IF iv_field = 'MOB_NUMBER'
   OR iv_field = 'TEL_NUMBER'
   OR iv_field = 'FAX_NUMBER'.

    " Allow only: 0-9 + - ( ) space
    FIND REGEX '^[0-9+\-() ]+$'
         IN lv_value MATCH COUNT DATA(lv_cnt_phone).

    IF lv_cnt_phone = 0.
      add_error(
        iv_reqid = iv_reqid
        iv_field = iv_field
        iv_msg   = |{ iv_field } contains invalid characters.| ).
    ENDIF.

    RETURN.
  ENDIF.


  "-----------------------------------------------
  " 3) GENERAL SPECIAL CHECK
  "-----------------------------------------------
  DATA(lv_pattern) = '[^A-Za-z0-9 ._()\-\/]'.

  FIND REGEX lv_pattern IN lv_value MATCH COUNT DATA(lv_cnt).
  IF lv_cnt > 0.
    add_error(
      iv_reqid = iv_reqid
      iv_field = iv_field
      iv_msg   = |Field { iv_field } contains invalid characters.| ).
  ENDIF.

ENDMETHOD.


  method GET_ERRORS.
    rt_errors = zcl_fa25sap07_validator=>gt_error.
  endmethod.


  METHOD add_error_multi.
    LOOP AT it_fields INTO DATA(lv_field).
      add_error( iv_reqid = iv_reqid iv_field = lv_field iv_msg = iv_msg ).
    ENDLOOP.
  ENDMETHOD.


  method CHECK_DATE.

  DATA lv_raw     TYPE string.
  DATA lv_clean   TYPE string.
  DATA lv_date8   TYPE string.
  DATA lv_date    TYPE dats.

  lv_raw = iv_value.
  CONDENSE lv_raw NO-GAPS.

  IF lv_raw IS INITIAL.
    RETURN.  "rỗng thì để CHECK_REQUIRED lo
  ENDIF.

  "--- Bỏ hết ký tự phân cách
  lv_clean = lv_raw.
  REPLACE ALL OCCURRENCES OF '-' IN lv_clean WITH ''.
  REPLACE ALL OCCURRENCES OF '/' IN lv_clean WITH ''.
  REPLACE ALL OCCURRENCES OF '.' IN lv_clean WITH ''.

  "--- Phải đúng 8 ký tự
  IF strlen( lv_clean ) <> 8 OR lv_clean CO '[^0123456789]'.
    zcl_fa25sap07_validator=>add_error(
      iv_reqid = iv_reqid
      iv_field = iv_field
      iv_msg   = |Invalid date "{ iv_value }". Must be YYYYMMDD or DDMMYYYY.| ).
    RETURN.
  ENDIF.

  "--- Nếu YYYYMMDD
  IF lv_clean+4(4) CO '0123456789'.
    lv_date8 = lv_clean.

  "--- Nếu DDMMYYYY
  ELSE.
    lv_date8 = lv_clean+4(4) && lv_clean+2(2) && lv_clean(2).
  ENDIF.

  "--- Validate theo SAP date converter
  TRY.
      lv_date = lv_date8.
    CATCH cx_sy_conversion_no_date.
      zcl_fa25sap07_validator=>add_error(
        iv_reqid = iv_reqid
        iv_field = iv_field
        iv_msg   = |Invalid date "{ iv_value }". Cannot convert to valid date.| ).
      RETURN.
  ENDTRY.

endmethod.


  method CHECK_REQUIRED.
    IF iv_value IS INITIAL.
      zcl_fa25sap07_validator=>add_error(
        iv_reqid = iv_reqid
        iv_field = iv_field
        iv_msg   = |Field { iv_field } is required but not filled.| ).
    ENDIF.
  endmethod.
ENDCLASS.
