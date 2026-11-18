*&---------------------------------------------------------------------*
*& Report ZABAP_F11_02
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_02.

* 변수 선언.
DATA GV_RESULT TYPE I.

* selection screen - screen number : 1000
* selection screen에 input field 생성.
PARAMETERS PA_NUM TYPE I.

PARAMETERS PA_NUM1 TYPE I.

* PA_NUM 변수에 할당된 값을 GV_RESULT 변수에 할당.
*MOVE PA_NUM TO GV_RESULT.
GV_RESULT = PA_NUM.

* GV_RESUlT 변수에 1을 더하기.
*ADD 1 TO GV_RESULT.     "GV_RESULT변수에 ADD 뒤에 있는 숫자를 더함.
GV_RESULT = GV_RESULT + 1.


* 화면에 데이터 표시.
*WRITE 'Your Input : '.
*WRITE PA_NUM.

* 한 문장은 여러 라인으로 사용 가능.
WRITE: text-001, "'Your Input : ',
       PA_NUM.

NEW-LINE.
* 한 라인에 여러 문장이 사용 가능.
*WRITE 'Result : '. WRITE GV_RESULT.
WRITE: 'Result : '(res), GV_RESULT.
