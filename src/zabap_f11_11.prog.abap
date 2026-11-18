*&---------------------------------------------------------------------*
*& Report ZABAP_F11_11
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_11.

* Class Method Export Parameter에 대한 변수
DATA gv_result TYPE bc400_perc.

* Selection Screen : Screen Number - 1000
* Input / Output Field.
PARAMETERS : pa_act TYPE i,
             pa_max TYPE i.

* Call Static Method
CALL METHOD cl_bc400_mos_compute=>get_percentage
  EXPORTING
    iv_act        = pa_act
    iv_max        = pa_max
  IMPORTING
    ev_percentage = gv_result.

IF gv_result IS NOT INITIAL.
  WRITE :/ 'Result : ', gv_result, '%'.
ENDIF.
