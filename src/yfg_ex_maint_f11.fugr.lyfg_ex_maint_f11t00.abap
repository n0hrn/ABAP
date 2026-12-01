*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: YVM_DEPT_F11....................................*
TABLES: YVM_DEPT_F11, *YVM_DEPT_F11. "view work areas
CONTROLS: TCTRL_YVM_DEPT_F11
TYPE TABLEVIEW USING SCREEN '0100'.
DATA: BEGIN OF STATUS_YVM_DEPT_F11. "state vector
          INCLUDE STRUCTURE VIMSTATUS.
DATA: END OF STATUS_YVM_DEPT_F11.
* Table for entries selected to show on screen
DATA: BEGIN OF YVM_DEPT_F11_EXTRACT OCCURS 0010.
INCLUDE STRUCTURE YVM_DEPT_F11.
          INCLUDE STRUCTURE VIMFLAGTAB.
DATA: END OF YVM_DEPT_F11_EXTRACT.
* Table for all entries loaded from database
DATA: BEGIN OF YVM_DEPT_F11_TOTAL OCCURS 0010.
INCLUDE STRUCTURE YVM_DEPT_F11.
          INCLUDE STRUCTURE VIMFLAGTAB.
DATA: END OF YVM_DEPT_F11_TOTAL.

*.........table declarations:.................................*
TABLES: YT1002_F11                     .
