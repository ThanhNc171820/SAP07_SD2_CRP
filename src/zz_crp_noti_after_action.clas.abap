CLASS zz_crp_noti_after_action DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES /iwngw/if_notif_provider .

    CONSTANTS gc_provider_id TYPE /iwngw/notif_provider_id VALUE 'ZZ_CRP_AFTER_ACTION_EXECUTE'. "

    CLASS-METHODS get_provider_id
      RETURNING
        VALUE(result) TYPE string .
    CLASS-METHODS get_provider_status
      RETURNING
        VALUE(re_active) TYPE xflag .
    CLASS-METHODS _get_instance
      RETURNING
        VALUE(rh_instance) TYPE REF TO zz_crp_noti_after_action .

  PROTECTED SECTION.
    CLASS-DATA gf_instance TYPE REF TO zz_crp_noti_after_action .

  PRIVATE SECTION.
ENDCLASS.



CLASS ZZ_CRP_NOTI_AFTER_ACTION IMPLEMENTATION.


  METHOD /iwngw/if_notif_provider~get_notification_parameters.

  ENDMETHOD.


  METHOD /iwngw/if_notif_provider~get_notification_type.


    IF iv_type_key = gc_provider_id.
      es_notification_type-type_key       = iv_type_key.
      es_notification_type-version        = iv_type_version.

      CLEAR et_notification_action[].
    ELSE.
      RAISE EXCEPTION TYPE /iwngw/cx_notif_provider
        EXPORTING

          provider_id = gc_provider_id.
    ENDIF.

  ENDMETHOD.


METHOD /iwngw/if_notif_provider~get_notification_type_text.

  DATA lv_lang TYPE spras.

  CLEAR: es_type_text, et_action_text.

  lv_lang = sy-langu.
  SET LANGUAGE iv_language.


  IF iv_type_key = gc_provider_id.


    es_type_text-description        = TEXT-006. " 'Customer Registration Request'
    es_type_text-template_sensitive = TEXT-002. " 'Request {REQUEST_ID}...'



    CLEAR et_action_text[].

  ELSE.
    CLEAR es_type_text.
  ENDIF.

  SET LANGUAGE lv_lang.

ENDMETHOD.


  METHOD /iwngw/if_notif_provider~handle_action.
    " This method handles backend logic when a user clicks an action button *on the notification*.
    " Since we defined no actions in GET_NOTIFICATION_TYPE, this can remain empty.
    es_result-success = abap_true. " Indicate success (no action needed)
    es_result-delete_on_return = abap_true. " Notification can be deleted after showing
  ENDMETHOD.


  METHOD /iwngw/if_notif_provider~handle_bulk_action.
    " Handles bulk actions if defined. Can remain empty if no bulk actions needed.

  ENDMETHOD.


  METHOD get_provider_id.
    " This method isn't part of the standard interface but might be useful for checks
    result = gc_provider_id.
  ENDMETHOD.


  METHOD get_provider_status.
    " This method isn't part of the standard interface but checks if the provider is active in config
    TRY.
        re_active = /iwngw/cl_notification_api=>get_provider_config( gc_provider_id )-active.
      CATCH /iwngw/cx_notification_api.
        re_active = abap_false.
    ENDTRY.
  ENDMETHOD.


  METHOD _get_instance.
    " Standard Singleton pattern implementation
    IF gf_instance IS NOT BOUND.
      CREATE OBJECT gf_instance.
      " gf_instance->gf_service = cl_swf_push_notif_services=>get_instance( ). " Only needed if using workflow services
    ENDIF.
    rh_instance = gf_instance.
  ENDMETHOD.
ENDCLASS.
