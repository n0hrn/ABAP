*&---------------------------------------------------------------------*
*& Report ZABAP_F11_04
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_04.

* 변수 선언.
DATA: GV_RESULT TYPE P LENGTH 3 DECIMALS 2,
      GV_STR    TYPE STRING VALUE 'abcdefg'.

*GV_RESULT = '999.99'.

GV_RESULT = 10 / 4.
WRITE: '나눗셈 / 연산자 : ',
       GV_RESULT.

NEW-LINE.
* 밑줄 표시.
ULINE.

GV_RESULT = 10 DIV 4.
WRITE:/ '나눗셈 DIV 연산자 : ',
      GV_RESULT.
ULINE.

* 문자열 길이 함수.
GV_RESULT = STRLEN( GV_STR ).
WRITE:/ '문자열 길이 : ', GV_RESULT.

* 지수.
GV_RESULT = 4 ** 3.
WRITE:/ '지수 연산자 ** : ', GV_RESULT.

* 변수에 할당된 값 삭제.
CLEAR GV_RESULT.
ULINE.
WRITE:/ 'GV_RESULT : ', GV_RESULT.
