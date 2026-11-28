*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZMAJOR_F11M.....................................*
TABLES: ZMAJOR_F11M, *ZMAJOR_F11M. "view work areas
CONTROLS: TCTRL_ZMAJOR_F11M
TYPE TABLEVIEW USING SCREEN '0020'.
DATA: BEGIN OF STATUS_ZMAJOR_F11M. "state vector
          INCLUDE STRUCTURE VIMSTATUS.
DATA: END OF STATUS_ZMAJOR_F11M.
* Table for entries selected to show on screen
DATA: BEGIN OF ZMAJOR_F11M_EXTRACT OCCURS 0010.
INCLUDE STRUCTURE ZMAJOR_F11M.
          INCLUDE STRUCTURE VIMFLAGTAB.
DATA: END OF ZMAJOR_F11M_EXTRACT.
* Table for all entries loaded from database
DATA: BEGIN OF ZMAJOR_F11M_TOTAL OCCURS 0010.
INCLUDE STRUCTURE ZMAJOR_F11M.
          INCLUDE STRUCTURE VIMFLAGTAB.
DATA: END OF ZMAJOR_F11M_TOTAL.

*...processing: ZVSTUDENT_F11M..................................*
TABLES: ZVSTUDENT_F11M, *ZVSTUDENT_F11M. "view work areas
CONTROLS: TCTRL_ZVSTUDENT_F11M
TYPE TABLEVIEW USING SCREEN '0001'.
DATA: BEGIN OF STATUS_ZVSTUDENT_F11M. "state vector
          INCLUDE STRUCTURE VIMSTATUS.
DATA: END OF STATUS_ZVSTUDENT_F11M.
* Table for entries selected to show on screen
DATA: BEGIN OF ZVSTUDENT_F11M_EXTRACT OCCURS 0010.
INCLUDE STRUCTURE ZVSTUDENT_F11M.
          INCLUDE STRUCTURE VIMFLAGTAB.
DATA: END OF ZVSTUDENT_F11M_EXTRACT.
* Table for all entries loaded from database
DATA: BEGIN OF ZVSTUDENT_F11M_TOTAL OCCURS 0010.
INCLUDE STRUCTURE ZVSTUDENT_F11M.
          INCLUDE STRUCTURE VIMFLAGTAB.
DATA: END OF ZVSTUDENT_F11M_TOTAL.

*.........table declarations:.................................*
TABLES: ZMAJORT_F11                    .
TABLES: ZMAJOR_F11                     .
TABLES: ZSTUDENT_F11                   .
