*&---------------------------------------------------------------------*
*& Report ZBC400_F11_COMPUTE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zbc400_f11_subroutine MESSAGE-ID zmessage_f11.

TYPES ty_result TYPE p LENGTH 16 DECIMALS 2.

PARAMETERS : pa_int1 TYPE i,
             pa_op   TYPE c LENGTH 1,
             pa_int2 TYPE i.

DATA gv_result TYPE p LENGTH 16 DECIMALS 2.

IF pa_op = '+' OR
   pa_op = '-' OR
   pa_op = '*' OR
 ( pa_op = '/' AND pa_int2 NE 0 ).

  CASE pa_op.
    WHEN '+'.
      gv_result = pa_int1 + pa_int2.
    WHEN '-'.
      gv_result = pa_int1 - pa_int2.
    WHEN '*'.
      gv_result = pa_int1 * pa_int2.
    WHEN '/'.
      gv_result = pa_int1 / pa_int2.
  ENDCASE.

  WRITE :/ 'Result : ', gv_result.

ELSEIF pa_op = '/' AND pa_int2 = 0.
  MESSAGE i005.

ELSEIF pa_op = '%'.
  PERFORM calc_percentage USING pa_int1
                                pa_int2
                       CHANGING gv_result.
ELSE.
  MESSAGE i004.
ENDIF.

*&---------------------------------------------------------------------*
*& Form CALC_PERCENTAGE
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM calc_percentage USING VALUE(pv_act) TYPE i
                           VALUE(pv_max) TYPE i
                    CHANGING VALUE(cv_result) TYPE ty_result.

  IF pv_max = 0.
    WRITE: / 'Warning: Division by zero is not possible'.
  ELSE.
    cv_result = pv_act / pv_max * 100.
    WRITE: / 'Result :', cv_result, '%'.
  ENDIF.

ENDFORM.
