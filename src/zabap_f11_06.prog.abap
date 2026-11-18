*&---------------------------------------------------------------------*
*& Report ZABAP_F11_06
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_06.

* 반복문 처리 결과 값 - 빈 변수/값이 담긴 변수  선언
DATA : gv_result TYPE i,
       gv_num    TYPE i VALUE 0.
* 상수 선언
CONSTANTS : gc_num TYPE i VALUE 10.

* Selection Screen - Screen number : 1000
* Input / Output Field
PARAMETERS pa_num TYPE i.

*&---------------------------------------------------------------------*
* DO ~ ENDDO Loop Statement
DO.
* Loop Count가 화면에 입력된 숫자보다 크면 반복 종료
  IF  sy-index > pa_num.
    EXIT.
  ENDIF.
  gv_result += sy-index.
ENDDO.

WRITE : 'Result : ', gv_result.

*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& DO n TIMES ~ ENDO Loop Statement
CLEAR gv_result.

DO 100 TIMES.
  gv_result += sy-index.
ENDDO.

WRITE :/ 'Result : ', gv_result.
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
* WHILE ~ ENDWHILE Loop Statement
* WHILE Condition이 참이면 반복, 거짓이면 종료
CLEAR gv_result.

WHILE pa_num >= sy-index.
  gv_result += sy-index.
ENDWHILE.

WRITE :/ 'Result : ', gv_result.
*&---------------------------------------------------------------------*
