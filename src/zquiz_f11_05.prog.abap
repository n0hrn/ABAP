*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_05
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_05.

DATA : gv_result TYPE i.
*       gv_num    TYPE i VALUE 1.

PARAMETERS pa_dan TYPE i.

IF pa_dan BETWEEN 2 AND 9.
  DO 9 TIMES.
    gv_result = pa_dan * sy-index.
    WRITE :/ pa_dan, 'x ', sy-index, ' = ', gv_result.
*    gv_num += 1.
  ENDDO.

* WHILE 사용 시
*WHILE sy-index < 10.
*  gv_result = pa_dan * sy-index.
*  WRITE :/ pa_dan, 'x ', sy-index, ' = ', gv_result.
*ENDWHILE.

ELSEIF pa_dan < 2.
  WRITE :/ '2 이상을 입력해주세요.'.

ELSEIF pa_dan > 8.
  WRITE :/ '9 이하를 입력해주세요.'.

ENDIF.
