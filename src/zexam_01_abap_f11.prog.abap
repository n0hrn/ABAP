*&---------------------------------------------------------------------*
*& Report ZEXAM_01_ABAP_11
*&---------------------------------------------------------------------*
*& Program     : ZEXAM_01_ABAP_11
*& Title       : ABAP 시험
*&---------------------------------------------------------------------*
*& Description : ABAP 시험_1 / Level 6 Report Program 1
*&---------------------------------------------------------------------*
*& Author      : 노현민
*& Created     : 2026.11.30
*&---------------------------------------------------------------------*
REPORT zexam_01_abap_f11 MESSAGE-ID zmessage_11.
*&---------------------------------------------------------------------*
*& 1. 타입 / 데이터 선언
*&---------------------------------------------------------------------*
* Global Structure ZBS_FLIGHT_F_11을 INCLUDE TYPE으로 참조하는 Flat Structure Type 선언
TYPES : BEGIN OF ts_emp.
          INCLUDE TYPE zsemployee_11.
TYPES :  END OF ts_emp.

TYPES : tr_psnr TYPE RANGE OF ts_emp-pernr,
        tr_dpnb TYPE RANGE OF ts_emp-orgeh,
        tr_brdy TYPE RANGE OF ts_emp-gbdat.

TYPES : tt_emp TYPE TABLE OF ts_emp.

DATA : gt_emp TYPE TABLE OF ts_emp,
       gs_emp TYPE ts_emp.

DATA go_salv TYPE REF TO cl_salv_table.         " SALV 출력용 참조변수
*&---------------------------------------------------------------------*
*& 2. Selection Screen
*&---------------------------------------------------------------------*
SELECT-OPTIONS : so_psnr FOR gs_emp-pernr,
                 so_dpnb FOR gs_emp-orgeh,
                 so_brdy FOR gs_emp-gbdat NO-EXTENSION.
PARAMETERS : pa_name LIKE gs_emp-ename,
             pa_dpnm LIKE gs_emp-orgtx.
SELECTION-SCREEN SKIP 1.
PARAMETERS : pa_gen1 RADIOBUTTON GROUP rg1 DEFAULT 'X',
             pa_gen2 RADIOBUTTON GROUP rg1,
             pa_gen3 RADIOBUTTON GROUP rg1.

*&---------------------------------------------------------------------*
*& 3. ABAP Event : Subroutine 실행부는 Actual Parameter
*&---------------------------------------------------------------------*
INITIALIZATION.

AT SELECTION-SCREEN.
  PERFORM input_check USING pa_name pa_dpnm.

START-OF-SELECTION.
  PERFORM get_data USING so_psnr[] so_dpnb[] pa_name pa_dpnm
                   CHANGING gt_emp.
*&---------------------------------------------------------------------*
*& 4-1. Function Module 'FIMA_DAYS_AND_MONTHS_AND_YEARS' : 근속년수
*&---------------------------------------------------------------------*
  LOOP AT gt_emp INTO gs_emp.
    CALL FUNCTION 'FIMA_DAYS_AND_MONTHS_AND_YEARS'
      EXPORTING
        i_date_from = gs_emp-begda
        i_date_to   = sy-datum
      IMPORTING
        e_years     = gs_emp-kyear.
*&---------------------------------------------------------------------*
*& 4-2. Function Module 'GET_DOMAIN_VALUES' : 성별 필드 처리 로직
*&---------------------------------------------------------------------*
    CALL FUNCTION 'Z_CALC_AGE_F11'
      EXPORTING
        iv_birth = gs_emp-gbdat
      IMPORTING
        ev_lage  = gs_emp-krage.

*&---------------------------------------------------------------------*
*& 4-3. Function Module 'GET_DOMAIN_VALUES' : 성별 필드 처리 로직
*&---------------------------------------------------------------------*
  MODIFY gt_emp FROM gs_emp TRANSPORTING kyear krage gesch_k.
  CLEAR gs_emp.
  ENDLOOP.

*&---------------------------------------------------------------------*
*& 5. SALV 화면 출력
*&---------------------------------------------------------------------*
  TRY.
      CALL METHOD cl_salv_table=>factory
        IMPORTING
          r_salv_table = go_salv
        CHANGING
          t_table      = gt_emp.
      CALL METHOD go_salv->if_salv_gui_om_table_action~display.

    CATCH cx_salv_msg.
  ENDTRY.

*&---------------------------------------------------------------------*
*& Subroutine
*&---------------------------------------------------------------------*
*& Form input_check : pa_name, pa_dpnm 중 하나라도 3글자 미만이면 에러
*&---------------------------------------------------------------------*
FORM input_check USING pv_name TYPE zeename_11
                       pv_dpnm TYPE zeorgtx_11.
  IF strlen( pv_name ) < 3 OR strlen( pv_dpnm ) < 3.
    MESSAGE e000(zmessage_11).
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form get_date : 4개의 테이블을 JOIN해서 값을 가져옴. / 이후 Function Module로 빈 필드값 채우기
*&---------------------------------------------------------------------*
FORM get_data USING pv_psnr TYPE tr_psnr
                    pv_dpnb TYPE tr_dpnb
                    pv_name TYPE zeename_11
                    pv_dpnm TYPE zeorgtx_11
           CHANGING cv_emp  TYPE tt_emp.

  DATA ls_emp TYPE ts_emp.

  SELECT a~pernr a~ename b~orgeh b~orgtx a~begda a~gbdat a~gesch c~cell c~email c~tel d~home d~office
    INTO CORRESPONDING FIELDS OF TABLE cv_emp
    FROM zt1001_11 AS a
    JOIN zt1002_11 AS b ON a~orgeh = b~orgeh
    JOIN zt1003_11 AS c ON a~pernr = c~pernr
    JOIN zt1004_11 AS d ON a~pernr = d~pernr
    WHERE a~pernr IN pv_psnr
      AND b~orgeh IN pv_dpnb.
ENDFORM.
