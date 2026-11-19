*&---------------------------------------------------------------------*
*& Report ZABAP_F11_12
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_12.

* Local Class Definition.
CLASS lcl_compute DEFINITION.
  PUBLIC SECTION.
*   Static Method Definition.
    CLASS-METHODS get_percentage
      IMPORTING iv_act    TYPE i
                iv_max    TYPE i
      EXPORTING ev_result TYPE bc400_perc
*      EXCEPTIONS division_by_zero.   "" Classic Exception
      RAISING   cx_pt_division_by_zero. "" Exception Class를 사용 시 RASING 구문을 사용
ENDCLASS.

* Local Class Implemetatation.
CLASS lcl_compute IMPLEMENTATION.
  METHOD get_percentage.
    IF iv_max = 0.
*      RAISE division_by_zero.                       "" Classic Exception 발생 -> RAISE
      RAISE EXCEPTION TYPE cx_pt_division_by_zero.  "" Exception Class 발생 -> RAISE EXCEPTION TYPE
    ELSE.
      ev_result = iv_act / iv_max * 100.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

DATA gv_result TYPE bc400_perc.

PARAMETERS : pa_act TYPE i,
             pa_max TYPE i.

START-OF-SELECTION.
  CALL METHOD lcl_compute=>get_percentage
    EXPORTING
      iv_act           = pa_act
      iv_max           = pa_max
    IMPORTING
      ev_result        = gv_result
    EXCEPTIONS
*      division_by_zero = 1
      OTHERS           = 2.

  IF sy-subrc <> 0.
*   MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*     WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

* Exception Class 처리
  TRY.
      CALL METHOD lcl_compute=>get_percentage
        EXPORTING
          iv_act    = pa_act
          iv_max    = pa_max
        IMPORTING
          ev_result = gv_result.
    CATCH cx_pt_division_by_zero.
  ENDTRY.
