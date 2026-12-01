*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_09_2
*&---------------------------------------------------------------------*
*& Program     : ZQUIZ_F11_09
*& Title       : 항공사별 월별 항공료 합계 조회
*& Description : SFLIGHT의 PAYMENTSUM을 항공사별/월별로 합산하여 SALV로 출력
*&               항공사 이름, 화폐단위는 SCARR에서 가져옴
*& Table       : SFLIGHT, SCARR
*&---------------------------------------------------------------------*
REPORT zquiz_f11_09_2.

*-- 조회용 구조 : 항공편 1건 = 1행
TYPES : BEGIN OF ts_raw,
          carrid     TYPE sflight-carrid,
          carrname   TYPE scarr-carrname,
          currcode   TYPE scarr-currcode,
          fldate     TYPE sflight-fldate,                " 여기서 월(MM)을 뽑아냄
          paymentsum TYPE sflight-paymentsum,
        END OF ts_raw.

*-- 출력용 구조 : 항공사 1개 = 1행, 월별 합계를 컬럼 12개로 펼침
TYPES : BEGIN OF ts_result,
          carrid   TYPE sflight-carrid,                  " 문자형 → COLLECT의 Key
          carrname TYPE scarr-carrname,
          currcode TYPE scarr-currcode,
          m01      TYPE sflight-paymentsum,              " 숫자형 → COLLECT 시 자동 합산
          m02      TYPE sflight-paymentsum,
          m03      TYPE sflight-paymentsum,
          m04      TYPE sflight-paymentsum,
          m05      TYPE sflight-paymentsum,
          m06      TYPE sflight-paymentsum,
          m07      TYPE sflight-paymentsum,
          m08      TYPE sflight-paymentsum,
          m09      TYPE sflight-paymentsum,
          m10      TYPE sflight-paymentsum,
          m11      TYPE sflight-paymentsum,
          m12      TYPE sflight-paymentsum,
        END OF ts_result.

DATA : gt_raw    TYPE TABLE OF ts_raw,
       gs_raw    TYPE ts_raw,
       gt_result TYPE TABLE OF ts_result,
       gs_result TYPE ts_result.

DATA : gv_from TYPE sflight-fldate,                     " 조회 시작일
       gv_to   TYPE sflight-fldate.                     " 조회 종료일

DATA : go_salv    TYPE REF TO cl_salv_table,            " SALV 객체
       go_columns TYPE REF TO cl_salv_columns_table.    " SALV 컬럼 관리 객체

*-- Selection Screen
SELECT-OPTIONS : so_car FOR gs_raw-carrid.              " Airline (범위)
PARAMETERS     : pa_year TYPE gjahr OBLIGATORY.         " Year (필수)

INITIALIZATION.
  pa_year = sy-datum(4).                                " 기본값 : 현재 연도

START-OF-SELECTION.

*-- 1. 조회 기간 : 입력 연도 1월 1일 ~ 12월 31일
  gv_from = pa_year && '0101'.
  gv_to   = pa_year && '1231'.

*-- 2. 조회 : SFLIGHT + SCARR JOIN
  SELECT a~carrid b~carrname b~currcode a~fldate a~paymentsum
    INTO CORRESPONDING FIELDS OF TABLE gt_raw
    FROM sflight AS a
    JOIN scarr   AS b
      ON a~carrid = b~carrid
   WHERE a~carrid IN so_car
     AND a~fldate BETWEEN gv_from AND gv_to.

*-- 3. 가공 : 해당 월 칸에 금액을 넣고 COLLECT로 항공사별 합산
  LOOP AT gt_raw INTO gs_raw.
    CLEAR gs_result.                                    " 이전 행 금액이 남지 않게 초기화

    gs_result-carrid   = gs_raw-carrid.
    gs_result-carrname = gs_raw-carrname.
    gs_result-currcode = gs_raw-currcode.

    CASE gs_raw-fldate+4(2).                            " YYYYMMDD에서 MM 추출
      WHEN '01'. gs_result-m01 = gs_raw-paymentsum.
      WHEN '02'. gs_result-m02 = gs_raw-paymentsum.
      WHEN '03'. gs_result-m03 = gs_raw-paymentsum.
      WHEN '04'. gs_result-m04 = gs_raw-paymentsum.
      WHEN '05'. gs_result-m05 = gs_raw-paymentsum.
      WHEN '06'. gs_result-m06 = gs_raw-paymentsum.
      WHEN '07'. gs_result-m07 = gs_raw-paymentsum.
      WHEN '08'. gs_result-m08 = gs_raw-paymentsum.
      WHEN '09'. gs_result-m09 = gs_raw-paymentsum.
      WHEN '10'. gs_result-m10 = gs_raw-paymentsum.
      WHEN '11'. gs_result-m11 = gs_raw-paymentsum.
      WHEN '12'. gs_result-m12 = gs_raw-paymentsum.
    ENDCASE.

    COLLECT gs_result INTO gt_result.                   " Key가 같으면 숫자 필드 합산, 없으면 새 행 추가
  ENDLOOP.

  SORT gt_result BY carrid.

*-- 4. 출력 : SALV
  TRY.
      CALL METHOD cl_salv_table=>factory
        IMPORTING
          r_salv_table = go_salv
        CHANGING
          t_table      = gt_result.

      " 컬럼 제목 변경 : M01 ~ M12 → 1월 ~ 12월
      go_columns = go_salv->get_columns( ).             " 컬럼 관리 객체 가져오기

      go_columns->get_column( 'M01' )->set_long_text( '1월' ).
      go_columns->get_column( 'M02' )->set_long_text( '2월' ).
      go_columns->get_column( 'M03' )->set_long_text( '3월' ).
      go_columns->get_column( 'M04' )->set_long_text( '4월' ).
      go_columns->get_column( 'M05' )->set_long_text( '5월' ).
      go_columns->get_column( 'M06' )->set_long_text( '6월' ).
      go_columns->get_column( 'M07' )->set_long_text( '7월' ).
      go_columns->get_column( 'M08' )->set_long_text( '8월' ).
      go_columns->get_column( 'M09' )->set_long_text( '9월' ).
      go_columns->get_column( 'M10' )->set_long_text( '10월' ).
      go_columns->get_column( 'M11' )->set_long_text( '11월' ).
      go_columns->get_column( 'M12' )->set_long_text( '12월' ).

      go_columns->set_optimize( abap_true ).            " 컬럼 너비를 제목에 맞춰 자동 조절

      CALL METHOD go_salv->if_salv_gui_om_table_action~display.

    CATCH cx_salv_msg.
  ENDTRY.
