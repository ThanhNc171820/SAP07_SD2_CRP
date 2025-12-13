class ZCL_INBOX_ZCRP_HIDE definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_WF_TASK_SUPPORT .
protected section.
private section.
ENDCLASS.



CLASS ZCL_INBOX_ZCRP_HIDE IMPLEMENTATION.


  METHOD if_wf_task_support~get_multiple_task_support.

    LOOP AT ch_tasks_supports ASSIGNING FIELD-SYMBOL(<fs_task_supports>)
      WHERE task = 'TS92400029'.

      <fs_task_supports>-workflowlog = abap_false.

      <fs_task_supports>-release = abap_false.

      <fs_task_supports>-forward = abap_false.

      <fs_task_supports>-resubmit = abap_false.

      <fs_task_supports>-claim = abap_false.

      <fs_task_supports>-processinglogs = abap_false.

    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
