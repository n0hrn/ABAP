*&---------------------------------------------------------------------*
*& Report ZABAP_F11_10
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_10.

* Function Module 호출 후 Export Parameter 값을 받을 변수 선언
DATA : gv_daynr  TYPE hrvsched-daynr,
       gv_daytxt TYPE hrvsched-daytxt.

* Selection Screen : Screen Number - 10000
* Input / Output Field
PARAMETERS : pa_date TYPE dats, " Date Data Type
             pa_langu TYPE sy-langu.

* Call Function Module
CALL FUNCTION 'RH_GET_DATE_DAYNAME'
  EXPORTING
    langu               = pa_langu
    date                = pa_date
*   calid               =
  IMPORTING
    daynr               = gv_daynr
    daytxt              = gv_daytxt
*   dayfree             =
  EXCEPTIONS
    no_langu            = 1
    no_date             = 2
    no_daytxt_for_langu = 3
    invalid_date        = 4
    OTHERS              = 5.

IF sy-subrc <> 0.
* Implement suitable error handling here
ENDIF.
*** Error Handling은 IF 조건문 또는 CASE 조건문으로 할 수 있다
CASE sy-subrc.
  WHEN 0.
    WRITE :/ '요일 숫자 : ', gv_daynr,
           / '요일 이름 : ', gv_daytxt.
  WHEN 1.
    WRITE :/ 'Language를 잘못 입력하였습니다.'.
  WHEN 2.
    WRITE :/ '날짜가 입력되지 않았습니다.'.
  WHEN 3.
    WRITE :/ 'Language에 대한 이름이 없습니다.'.
  WHEN 4.
    WRITE :/ 'Date를 잘못 입력하였습니다'.
  WHEN 5.
    WRITE :/ '알 수 없는 오류가 발생했습니다.'.
  WHEN OTHERS.
ENDCASE.
