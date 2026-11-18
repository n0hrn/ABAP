*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_06
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_06.

DATA : gv_result TYPE i,

*      몇단인지 판단할 단수 선언
       gv_first  TYPE i VALUE 1.

PARAMETERS pa_dan TYPE i.

IF pa_dan BETWEEN 2 AND 9.
**  내가 한 WHILE 중첩문 풀이
*  WHILE gv_first <= pa_dan.
*    WHILE sy-index < 10.
*      gv_result = gv_first * sy-index.
*      WRITE :/ gv_first, 'x ', sy-index, ' = ', gv_result.
*    ENDWHILE.
*    WRITE :/ sy-uline.
*    gv_first += 1.
*  ENDWHILE.

*  강사님 DO 중첩
  DO pa_dan TIMES.
  gv_first = sy-index.

*    만약 1단을 건너뛰고 싶으면, CONTINUE 활용.
    IF gv_first = 1.
      CONTINUE.
    ENDIF.


    DO 9 TIMES.
      gv_result = gv_first * sy-index.
      WRITE :/ gv_first, 'x', sy-index, '=', gv_result.
    ENDDO.
    ULINE.
  ENDDO.

ELSEIF pa_dan < 2.
  WRITE :/ '2 이상을 입력해주세요.'.

ELSEIF pa_dan > 8.
  WRITE :/ '9 이하를 입력해주세요.'.

ENDIF.
