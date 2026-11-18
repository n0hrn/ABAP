*&---------------------------------------------------------------------*
*& Report ZBC400_F11_HELLO
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZBC400_F11_HELLO.

* Selcetion screen - screen number : 1000번.
* Input field - 데이터 타입 문자열 - 입력값 문자열 입력.
PARAMETERS: pa_name TYPE string.
*PARAMETERS pa_title TYPE string.
*PARAMETERS:
*  PA_NAME  TYPE STRING,
*  PA_TITLE TYPE STIRNG.


* Text Output.
WRITE 'Hello World'(hwd).

* 다음 라인에 데이터 표시.
NEW-LINE.

WRITE 'Hello, '(hel).
WRITE PA_NAME.
*NEW-LINE.
* / 기호 NEW-LINE 같은 기능.
WRITE:/ 'Hello, '(hel),
        PA_NAME.
