*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_09
*&---------------------------------------------------------------------*
REPORT zquiz_f11_09.

*&---------------------------------------------------------------------*
*& Program     : ZQUIZ_F11_09
*& Title       : 항공사별 월별 항공료 합계 조회
*&---------------------------------------------------------------------*
*& Description :
*&   - SFLIGHT의 항공료 합(PAYMENTSUM)을 항공사별, 월별(1~12월)로 집계
*&   - 항공사 이름(CARRNAME), 화폐단위(CURRCODE)는 SCARR에서 가져옴
*&   - 출력은 SALV(CL_SALV_TABLE) 사용
*& Input       :
*&   - SO_CAR  : 항공사 (Select-Options)
*&   - PA_YEAR : 연도 (기본값 : 현재 연도)
*& Output      : Airline / Airline name / Currency / 1월 ~ 12월
*& Table       : SFLIGHT, SCARR
*& Created     : 2026.11.29
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& 1. 타입 / 데이터 선언
*&---------------------------------------------------------------------*
* (1) 조회용 구조 : DB에서 읽어온 원본 데이터 (항공편 1건 = 1행)
TYPES : BEGIN OF ts_raw,
          carrid     TYPE sflight-carrid,               " 항공사 ID
          carrname   TYPE scarr-carrname,               " 항공사 이름 (SCARR)
          currcode   TYPE scarr-currcode,               " 화폐단위 (SCARR)
          fldate     TYPE sflight-fldate,               " 출발일 → 여기서 '월'을 뽑아냄
          paymentsum TYPE sflight-paymentsum,           " 항공료 합
        END OF ts_raw.

* (2) 출력용 구조 : 항공사 1개 = 1행, 월별 합계를 컬럼 12개로 펼침
TYPES : BEGIN OF ts_result,
          carrid   TYPE sflight-carrid,                 " ┐ 문자형 필드 → COLLECT의 Key 역할
          carrname TYPE scarr-carrname,                 " │ (같은 값끼리 한 줄로 묶임)
          currcode TYPE scarr-currcode,                 " ┘
          m01      TYPE sflight-paymentsum,             " ┐ 숫자형 필드 → COLLECT 시 자동으로 더해짐
          m02      TYPE sflight-paymentsum,             " │
          m03      TYPE sflight-paymentsum,             " │
          m04      TYPE sflight-paymentsum,             " │
          m05      TYPE sflight-paymentsum,             " │
          m06      TYPE sflight-paymentsum,             " │
          m07      TYPE sflight-paymentsum,             " │
          m08      TYPE sflight-paymentsum,             " │
          m09      TYPE sflight-paymentsum,             " │
          m10      TYPE sflight-paymentsum,             " │
          m11      TYPE sflight-paymentsum,             " │
          m12      TYPE sflight-paymentsum,             " ┘ 12월
        END OF ts_result.

DATA : gt_raw    TYPE TABLE OF ts_raw,                  " 조회 결과 (원본)
       gs_raw    TYPE ts_raw,                           " 원본 Work Area
       gt_result TYPE TABLE OF ts_result,               " 출력용 Internal Table (SALV에 넘김)
       gs_result TYPE ts_result,                        " 출력용 Work Area
       gv_carrid TYPE sflight-carrid.                   " SELECT-OPTIONS 선언용 변수 (FOR 뒤에는 변수가 와야 함)

DATA : gv_from TYPE sflight-fldate,                     " 조회 시작일 (올해 01.01)
       gv_to   TYPE sflight-fldate.                     " 조회 종료일 (올해 12.31)

DATA : go_alv TYPE REF TO cl_salv_table.                " SALV 객체 (참조 변수)

*&---------------------------------------------------------------------*
*& 2. Selection Screen
*&---------------------------------------------------------------------*
SELECT-OPTIONS : so_car FOR gv_carrid.                  " Airline : 범위 입력 (비워두면 전체 항공사)
PARAMETERS     : pa_year TYPE gjahr OBLIGATORY.         " Year : 단일 입력, OBLIGATORY = 필수 입력

*&---------------------------------------------------------------------*
*& 3. 초기값 세팅
*&---------------------------------------------------------------------*
INITIALIZATION.     " 선택 화면이 뜨기 전 1회 실행
  pa_year = sy-datum(4).                                " 오늘 날짜(YYYYMMDD)의 앞 4자리 = 현재 연도

*&---------------------------------------------------------------------*
*& 4. 본 로직
*&---------------------------------------------------------------------*
START-OF-SELECTION.

  " (1) 조회 기간 만들기 : 입력 연도의 1월 1일 ~ 12월 31일
  gv_from = pa_year && '0101'.                          " && : 문자열 연결 → 20260101
  gv_to   = pa_year && '1231'.                          " → 20261231

  " (2) 조회 : SFLIGHT + SCARR JOIN
  SELECT a~carrid b~carrname b~currcode a~fldate a~paymentsum
    INTO CORRESPONDING FIELDS OF TABLE gt_raw
    FROM sflight AS a
    JOIN scarr   AS b
      ON a~carrid = b~carrid                            " JOIN 키 : 항공사 ID
   WHERE a~carrid IN so_car                             " Select-Option → IN
     AND a~fldate BETWEEN gv_from AND gv_to.            " 입력 연도 범위

  IF sy-subrc <> 0.                                     " 조회 데이터가 없으면
    MESSAGE '조회되는 데이터가 없습니다.' TYPE 'S' DISPLAY LIKE 'E'.    " 메시지 표시 후
    RETURN.                                             " 아래 로직을 실행하지 않고 종료
  ENDIF.

  " (3) 가공 : 항공편 1건씩 꺼내서 해당 '월' 컬럼에 금액을 넣고 COLLECT로 누적
  LOOP AT gt_raw INTO gs_raw.
    CLEAR gs_result.                                    " 이전 행의 월 금액이 남지 않도록 반드시 초기화

    gs_result-carrid   = gs_raw-carrid.                 " Key 필드 복사
    gs_result-carrname = gs_raw-carrname.
    gs_result-currcode = gs_raw-currcode.

    CASE gs_raw-fldate+4(2).                            " fldate(YYYYMMDD)의 5번째부터 2자리 = 월(MM)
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

    COLLECT gs_result INTO gt_result.
    " COLLECT : Key(문자형 필드 carrid, carrname, currcode)가 같은 행이 이미 있으면
    "           숫자형 필드(m01~m12)를 더하고, 없으면 새 행으로 추가
    " → 항공사별로 한 줄이 되고, 월별 금액이 자동으로 합산됨
  ENDLOOP.

  SORT gt_result BY carrid.                             " 항공사 ID 오름차순 정렬

  " (4) 출력 : SALV
  PERFORM display_alv.

*&---------------------------------------------------------------------*
*& Form display_alv : SALV로 gt_result 출력 (CALL METHOD 방식)
*&---------------------------------------------------------------------*
FORM display_alv.

  DATA : lo_columns TYPE REF TO cl_salv_columns_table,  " 컬럼 전체 관리 객체
         lo_column  TYPE REF TO cl_salv_column,         " 컬럼 1개 객체
         lv_num     TYPE n LENGTH 2,                    " 월 번호 (01 ~ 12)
         lv_colname TYPE lvc_fname,                     " 컬럼명 (M01 ~ M12)
         lv_text_s  TYPE scrtext_s,                     " 컬럼 제목 (짧은)
         lv_text_m  TYPE scrtext_m,                     " 컬럼 제목 (중간)
         lv_text_l  TYPE scrtext_l.                     " 컬럼 제목 (긴)

** 3. SALV 메소드 사용 / cl_salv_table=>factory
  TRY.
      " (1) SALV 객체 생성 : 출력할 Internal Table을 넘기면 go_alv에 객체가 담김
      CALL METHOD cl_salv_table=>factory
        IMPORTING
          r_salv_table = go_alv                         " 생성된 SALV 객체를 받음
        CHANGING
          t_table      = gt_result.                     " 출력할 Internal Table

      " (2) 컬럼 설정 : 컬럼 관리 객체 가져오기
      CALL METHOD go_alv->get_columns
        RECEIVING
          value = lo_columns.

      CALL METHOD lo_columns->set_optimize              " 컬럼 너비 자동 맞춤
        EXPORTING
          value = abap_true.

      " M01 ~ M12 컬럼 제목을 '1월' ~ '12월'로, 화폐 기준 컬럼을 CURRCODE로 지정
      DO 12 TIMES.
        lv_num     = sy-index.                          " 1 ~ 12 → 01 ~ 12
        lv_colname = |M{ lv_num }|.                     " M01, M02 ...
        lv_text_s  = |{ sy-index }월|.                  " 1월, 2월 ...
        lv_text_m  = lv_text_s.
        lv_text_l  = lv_text_s.

        CALL METHOD lo_columns->get_column              " 컬럼명으로 컬럼 1개 객체 가져오기
          EXPORTING
            columnname = lv_colname
          RECEIVING
            value      = lo_column.

        CALL METHOD lo_column->set_short_text EXPORTING value = lv_text_s.
        CALL METHOD lo_column->set_medium_text EXPORTING value = lv_text_m.
        CALL METHOD lo_column->set_long_text EXPORTING value = lv_text_l.

        CALL METHOD lo_column->set_currency_column      " 금액 표시 기준 화폐 컬럼
          EXPORTING
            value = 'CURRCODE'.
      ENDDO.

      " (3) 출력
      CALL METHOD go_alv->if_salv_gui_om_table_action~display.

    CATCH cx_salv_msg cx_salv_not_found cx_salv_data_error.
      " cx_salv_msg        : factory(객체 생성) 실패
      " cx_salv_not_found  : get_column에서 컬럼명을 못 찾음
      " cx_salv_data_error : set_currency_column 오류
  ENDTRY.

ENDFORM.
