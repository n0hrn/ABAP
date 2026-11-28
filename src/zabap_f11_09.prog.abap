*&---------------------------------------------------------------------*
*& Report ZABAP_F11_09
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_09.

* Local Data Type 선언.
TYPES tv_result TYPE p LENGTH 16 DECIMALS 2.

* Global 변수 선언
DATA gv_result TYPE p LENGTH 16 DECIMALS 2.

* Selection Screen - Screen Number : 1000
* Input / Output Field
* Input Field의 TYPE과 Subroutine 안의 Actual Parameter의 TYPE이 같거나, TYPE any로 받거나 해야 함
PARAMETERS : pa_int1 TYPE i,
             pa_int2 TYPE i.

*** Call Subroutine
* Call by Value
*PERFORM call_by_value USING pa_int1
*                            pa_int2
*                            gv_result.

*** Call by Value and Result
*PERFORM call_by_vaule_result USING pa_int1 " Call by Value
*                                   pa_int2 " Call by Value
*                          CHANGING gv_result. " Call by Value & Result

*** Call by Reference
PERFORM call_by_reference USING pa_int1
                                pa_int2
                                gv_result.

WRITE :/ 'Result : ', gv_result,
       / 'pa_int1 : ', pa_int1,
       / 'pa_int2 : ', pa_int2.

*&---------------------------------------------------------------------*
*& Form call_by_value
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> PA_INT1
*&      --> PA_INT2
*&      --> GV_RESULT
*&---------------------------------------------------------------------*
FORM call_by_value USING VALUE(pv_int1) TYPE i
                         VALUE(pv_int2) TYPE i
*                        Subroutine 안에서는 LENGTH, DECIMALS 등 설정 불가. 대신 메인에 Local Data Type 선언하여 사용
                         VALUE(pv_result) TYPE tv_result.
*                        위에처럼 TYPE local data type / 아래처럼 LIKE Variable
*                        VALUE(pv_result) LIKE gv_result.
  pv_result = pv_int1 * pv_int2.

  pv_int1 = 100.
  pv_int2 = 200.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form call_by_vaule_result
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> PA_INT1
*&      --> PA_INT2
*&      <-- GV_RESULT
*&---------------------------------------------------------------------*
FORM call_by_vaule_result
*                          USING VALUE(pv_int1) TYPE i
*                                VALUE(pv_int2) TYPE i
*                       CHANGING VALUE(cv_result) TYPE tv_result.
                      CHANGING VALUE(pv_int1) TYPE i
                               VALUE(pv_int2) TYPE i
                               VALUE(cv_result) TYPE tv_result.

  cv_result = pv_int1 * pv_int2.

  pv_int1 = 100.
  pv_int2 = 200.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form call_by_reference
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> PA_INT1
*&      --> PA_INT2
*&      <-- GV_RESULT
*&---------------------------------------------------------------------*
FORM call_by_reference  USING pv_int1 TYPE i        " -> USING을 쓰나 CHANGING을 쓰나 똑같음
                              pv_int2 TYPE i        " -> USING은 서브루틴으로 전달되는 값이냐
                              cv_result TYPE tv_result.
*                    CHANGING cv_result TYPE tv_result.     " -> CHANGING은 리턴을 받는 결과값을 받는 파라미터냐

* Subroutine 안에서 생성된 변수는 Local Variable(지역변수)로, 해당 Subroutine에서만 사용 가능함.
  DATA lv_rest TYPE p LENGTH 16 DECIMALS 1.


  cv_result = pv_int1 * pv_int2.

  pv_int1 = 100.
  pv_int2 = 200.

ENDFORM.
