*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCRP_WF_APPR....................................*
DATA:  BEGIN OF STATUS_ZCRP_WF_APPR                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCRP_WF_APPR                  .
CONTROLS: TCTRL_ZCRP_WF_APPR
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCRP_WF_APPR                  .
TABLES: ZCRP_WF_APPR                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
