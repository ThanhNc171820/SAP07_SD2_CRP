FUNCTION zfm_crp_appr_rule.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_VKORG) TYPE  VKORG OPTIONAL
*"     REFERENCE(I_VTWEG) TYPE  VTWEG OPTIONAL
*"     REFERENCE(I_SPART) TYPE  SPART OPTIONAL
*"  TABLES
*"      ACTOR_TAB STRUCTURE  SWHACTOR
*"      AC_CONTAINER STRUCTURE  SWCONT
*"----------------------------------------------------------------------

  INCLUDE <cntn01>.

  DATA: lt_users TYPE TABLE OF uname,
        ls_actor LIKE LINE OF actor_tab.


  DATA: lv_vkorg TYPE vkorg,
        lv_vtweg TYPE vtweg,
        lv_spart TYPE spart.

  REFRESH actor_tab.

*--- 1. AC_CONTAINER
  swc_get_element ac_container 'I_VKORG' lv_vkorg.
  swc_get_element ac_container 'I_VTWEG' lv_vtweg.
  swc_get_element ac_container 'I_SPART' lv_spart.

*--- 2. SELECT
  SELECT uname
    FROM zcrp_wf_appr
    WHERE vkorg = @lv_vkorg
      AND vtweg = @lv_vtweg
      AND spart = @lv_spart
    INTO TABLE @lt_users.


  IF sy-subrc = 0.
    LOOP AT lt_users INTO DATA(lv_uname).
      ls_actor-otype = 'US'.
      ls_actor-objid = lv_uname.
      APPEND ls_actor TO actor_tab.
    ENDLOOP.
  ENDIF.

ENDFUNCTION.
