*&---------------------------------------------------------------------*
*& Report YEXAM_01_ABAP_F11_02
*&---------------------------------------------------------------------*
*& Program     : YEXAM_01_ABAP_F11_02
*& Title       : ABAP 시험 강사님 코드
*&---------------------------------------------------------------------*
*& Description : ABAP 시험_강사님 코드_3 / Level 6 Report Program 1
*&               (Join문으로 처리)
*&---------------------------------------------------------------------*
*& Author      : 노현민
*& Created     : 2026.12.01
*&---------------------------------------------------------------------*
REPORT yexam_01_abap_f11_03 MESSAGE-ID zmessage_f11.
*&---------------------------------------------------------------------*
*& 1. 타입 / 데이터 선언
*&---------------------------------------------------------------------*
*** SELECT 구문에서 ename의 조건절
DATA : gv_name  TYPE string,
       gv_orgtx TYPE string,
       gv_begda TYPE dats,
       gv_endda TYPE dats,
       gv_wyear TYPE int4.

*** 성별 라디오버튼 처리용 Range Variable - Internal Table & Work Area
DATA : rt_gesch TYPE RANGE OF yt1001_f11-gesch,
       rs_gesch LIKE LINE OF rt_gesch.

*** Internal Table and Work Area (조회 + 출력 겸용)
DATA : gt_output TYPE TABLE OF ysemp_f11,
       gs_output LIKE LINE OF gt_output.

*** INITIALIZATION에서 SELECT문을 써서 READ문으로 테이블을 읽어서 LOOP로 채우기
DATA : gt_t1003 TYPE TABLE OF yt1003_f11,
       gs_t1003 LIKE LINE OF gt_t1003,

       gt_t1004 TYPE TABLE OF yt1004_f11,
       gs_t1004 LIKE LINE OF gt_t1004.

*** SALV Object - Reference Variable.
DATA : go_salv TYPE REF TO cl_salv_table,
*** SALV의 컬럼 취득을 위한 변수
       go_columns TYPE REF TO cl_salv_columns.

*** Gender에 대한 Fixed Value & Text에 대한 변수
DATA : gt_gentext TYPE TABLE OF dd07v,
       gs_gentext LIKE LINE OF gt_gentext.

*** Selection Screen - Screen Number 1000.
*** Input Field
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-001.
  SELECT-OPTIONS : so_pernr FOR gs_output-pernr,
                   so_orgeh FOR gs_output-orgeh,
                   so_year  FOR gs_output-begda(4) NO-EXTENSION.
  PARAMETERS : pa_ename TYPE yvd_emp_f11-ename,
               pa_orgtx TYPE yvd_emp_f11-orgtx.
  SELECTION-SCREEN SKIP 1.
  PARAMETERS : pa_all RADIOBUTTON GROUP rb1 DEFAULT 'X',
               pa_man RADIOBUTTON GROUP rb1,
               pa_wom RADIOBUTTON GROUP rb1.
SELECTION-SCREEN END OF BLOCK b01.

INITIALIZATION.
  CALL FUNCTION 'GET_DOMAIN_VALUES'
    EXPORTING
      domname         = 'YDGESCH_F11'
    TABLES
      values_tab      = gt_gentext
    EXCEPTIONS
      no_values_found = 1
      OTHERS          = 2.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.

  SELECT * INTO TABLE gt_t1003 FROM yt1003_f11.

  SELECT * INTO TABLE gt_t1004 FROM yt1004_f11.

AT SELECTION-SCREEN.
*** Input check: 사원명 필드에 데이터 입력되었을 경우 3자리 이상 여부.
  IF pa_ename IS NOT INITIAL AND strlen( pa_ename ) < 3.
    MESSAGE e007.
  ENDIF.

*** Input check: 부서명 필드에 데이터 입력되었을 경우 3자리 이상 여부.
  IF pa_orgtx IS NOT INITIAL AND strlen( pa_orgtx ) < 3.
    MESSAGE e008.
  ENDIF.

START-OF-SELECTION.
  gv_name  = '%' && pa_ename && '%'.
  gv_orgtx = '%' && pa_orgtx && '%'.

*** 성별 처리 로직
  CASE 'X'.
    WHEN pa_man.
      rs_gesch-sign   = 'I'.
      rs_gesch-option = 'EQ'.
      rs_gesch-low    = '1'.
      APPEND rs_gesch TO rt_gesch.
    WHEN pa_wom.
      rs_gesch-sign   = 'I'.
      rs_gesch-option = 'EQ'.
      rs_gesch-low    = '2'.
      APPEND rs_gesch TO rt_gesch.
  ENDCASE.

*** 출생년도 처리 로직
  READ TABLE so_year INDEX 1.
  IF sy-subrc <> 0.
    gv_begda = '19000101'.
    gv_endda = '99991231'.
  ELSEIF so_year-low IS NOT INITIAL AND so_year-high IS INITIAL.
    gv_begda = so_year-low && '0101'.
    gv_endda = so_year-low && '1231'.
  ELSEIF so_year-low IS INITIAL AND so_year-high IS NOT INITIAL.
    gv_begda = '19000101'.
    gv_endda = so_year-high && '1231'.
  ELSEIF so_year-low IS NOT INITIAL AND so_year-high IS NOT INITIAL.
    gv_begda = so_year-low && '0101'.
    gv_endda = so_year-high && '1231'.
  ENDIF.

*** View → 출력 테이블로 바로 조회 (이름이 같은 필드만 담김)
  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE gt_output
    FROM yt1001_f11 AS a
    JOIN yt1002_f11 AS b ON a~orgeh = b~orgeh
   WHERE a~pernr IN so_pernr
     AND b~orgeh IN so_orgeh
     AND a~ename LIKE gv_name
     AND b~orgtx LIKE gv_orgtx
     AND a~gesch IN rt_gesch
     AND a~gbdat BETWEEN gv_begda AND gv_endda.

*** 빈 필드(성별 Text, 만나이, 근속년수) 채우기
  LOOP AT gt_output INTO gs_output.
    READ TABLE gt_t1003 INTO gs_t1003 WITH KEY pernr = gs_output-pernr.
    IF sy-subrc = 0.
      MOVE-CORRESPONDING gs_t1003 TO gs_output.
    ENDIF.

    READ TABLE gt_t1004 INTO gs_t1004 WITH KEY pernr = gs_output-pernr.
    IF sy-subrc = 0.
      MOVE-CORRESPONDING gs_t1004 TO gs_output.
    ENDIF.

    READ TABLE gt_gentext INTO gs_gentext WITH KEY domvalue_l = gs_output-gesch.
    IF sy-subrc = 0.
      gs_output-gestx = gs_gentext-ddtext.
    ENDIF.

    CALL FUNCTION 'Z_CALC_AGE_F11'
      EXPORTING
        iv_birth = gs_output-gbdat
      IMPORTING
        ev_lage  = gs_output-age.

    CALL FUNCTION 'FIMA_DAYS_AND_MONTHS_AND_YEARS'
      EXPORTING
        i_date_from = gs_output-begda
        i_date_to   = sy-datum
      IMPORTING
        e_years     = gv_wyear.

    gs_output-wyear = gv_wyear && `년`.

    MODIFY gt_output FROM gs_output.   " 현재 LOOP 중인 줄 수정
    CLEAR : gs_output, gs_gentext.
  ENDLOOP.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = go_salv
                              CHANGING  t_table      = gt_output ).

      go_salv->get_columns( )->set_optimize( 'X' ).

      go_salv->display( ).
    CATCH cx_salv_msg.
      MESSAGE 'ALV 생성 오류' TYPE 'I'.
  ENDTRY.
