*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_03
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_03 MESSAGE-ID zmessage_f11.

PARAMETERS : pa_radi TYPE i,
             pa_type TYPE c LENGTH 1.

DATA gv_result TYPE i.

CONSTANTS gc_pi TYPE f VALUE '3.141592'.

*** IF 만 쓰는 버전
*IF pa_type = 'S'.
*  gv_result = gc_pi * ( pa_radi ** 2 ).
*ELSEIF pa_type = 'R'.
*  gv_result = 2 * gc_pi * pa_radi.
*ELSE.
*  MESSAGE i006.
*ENDIF.

*** IF와 CASE 문을 쓴 버전
*IF pa_type = 'R' OR pa_type = 'S'.
*  CASE pa_type.
*    WHEN 'R'.
*      gv_result = gc_pi * pa_radi * 2.
*    WHEN 'S'.
*      gv_result = gc_pi * pa_radi ** 2.
*  ENDCASE.
*  WRITE :/ 'Result : ', gv_result.
*ELSE.
*  MESSAGE i006.
*ENDIF.

*** CASE문만 쓰는 버전
*CASE pa_type.
*  WHEN 'S'.
*    gv_result = gc_pi * pa_radi ** 2.
*  WHEN 'R'.
*    gv_result = 2 * gc_pi * pa_radi.
*  WHEN OTHERS.
*    MESSAGE i006.
*    RETURN.
*ENDCASE.

*** Function Module을 쓰는 버전
CALL FUNCTION 'Z_CALCU_CIRCLE_F11'
  EXPORTING
    iv_radi      = pa_radi
    iv_type      = pa_type
  IMPORTING
    ev_result    = gv_result
  EXCEPTIONS
    invalid_type = 1
    OTHERS       = 2.

IF sy-subrc <> 0.
* Implement suitable error handling here
  MESSAGE i004(zmessage_f11).
ELSE.
  WRITE : / 'Result : ', gv_result.
ENDIF.
