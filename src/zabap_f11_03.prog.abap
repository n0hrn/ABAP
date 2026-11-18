*&---------------------------------------------------------------------*
*& Report ZABAP_F11_03
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZABAP_F11_03.

* Local data type 선언.
* t: Type의 약어.
* v: Value 약어.
TYPES TV_PERC TYPE P LENGTH 3 DECIMALS 2.

* Variable(변수) 선언.
*DATA gv_percentage TYPE tv_prec.
*DATA gv_name TYPE c LENGTH 40.
*DATA gv_age TYPE i VALUE 30.

* 변수 이름 뒤에 TYPE 오면 data type 이름이,
* LIKE가 오면 앞에 선언된 변수 이름이.
* TYPE 뒤에 변수 이름 올 수 없고, LIKE 뒤에 Data type 올 수 없음.
* G : Global
* V : Value
DATA: GV_PERCENTAGE TYPE TV_PERC VALUE '90.9',
      GV_NAME       TYPE C LENGTH 40 VALUE 'Hong',
      GV_AGE        TYPE I VALUE 30,
      GV_NO         LIKE GV_AGE.

DATA: GV_FNAME(40) TYPE C,
      GV_PERC(8)   TYPE P DECIMALS 2.

* Global data type 사용 변수 선언.
DATA: GV_CARRID TYPE S_CARR_ID,
      GV_FLDATE TYPE S_DATE.

* 상수 선언.
* G : Global
* C : CONSTANTS 의 약어.
*CONSTANTS gc_pi TYPE p LENGTH 3 DECIMALS 2 VALUE '3.15'.
*CONSTANTS GC_PI TYPE TV_PERC VALUE '3.15'.
CONSTANTS GC_PI LIKE GV_PERCENTAGE VALUE '3.15'.

GV_AGE = -30.

MOVE 40 to gv_age.
WRITE GV_AGE.
