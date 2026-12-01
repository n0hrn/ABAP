*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_09_3
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_09_3.

*&---------------------------------------------------------------------*
*& Program     : ZQUIZ_F11_09
*& Title       : 항공사별 월별 항공료 합계 조회
*&---------------------------------------------------------------------*
*& Description :
*&   - SFLIGHT의 항공료 합(PAYMENTSUM)을 항공사별, 월별(1월 ~ 12월)로 합산
*&   - 항공사 이름(CARRNAME), 화폐단위(CURRCODE)는 SCARR에서 가져옴
*&   - 결과는 SALV(CL_SALV_TABLE)로 출력
*& Input       :
*&   - SO_CAR  : 항공사 (Select-Options, 범위 입력)
*&   - PA_YEAR : 연도 (기본값 : 현재 연도)
*& Output      :
*&   - Airline / Airline name / Currency / 1월 ~ 12월 (항공사 1개당 1행)
*& Table       : SFLIGHT, SCARR
*& Author      : 노현민
*& Created     : 2026.11.30
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& 1. 타입 / 데이터 선언
*&---------------------------------------------------------------------*
* (1) 조회용 Structure Type : DB에서 읽어온 원본 데이터 (항공편 1건 = 1행)
TYPES : BEGIN OF ty_s_raw,
          carrid     TYPE sflight-carrid,               " 항공사 ID
          carrname   TYPE scarr-carrname,               " 항공사 이름 (SCARR)
          currcode   TYPE scarr-currcode,               " 화폐단위 (SCARR)
          fldate     TYPE sflight-fldate,               " 출발일 → 여기서 월(MM)을 뽑아냄
          paymentsum TYPE sflight-paymentsum,           " 항공료 합
        END OF ty_s_raw, ty_t_raw TYPE TABLE OF ty_s_raw.     " ty_s_raw : 한 줄의 구조 / ty_t_raw : 그 줄들의 테이블 타입

* (2) 출력용 Structure Type : 항공사 1개 = 1행, 월별 합계를 컬럼 12개로 펼침
TYPES : BEGIN OF ty_s_result,
          carrid   TYPE sflight-carrid,                 " ┐ 문자형 필드 → COLLECT의 Key 역할
          carrname TYPE scarr-carrname,                 " │ (값이 같은 행끼리 한 줄로 묶임)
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
        END OF ty_s_result, ty_t_result TYPE TABLE OF ty_s_result.

DATA : gt_raw    TYPE ty_t_raw,                         " 조회 결과 (원본) Internal Table
       gs_raw    TYPE ty_s_raw,                         " 원본 Work Area (LOOP에서 한 줄씩 꺼낼 때 사용)
       gt_result TYPE ty_t_result,                      " 출력용 Internal Table (SALV에 넘김)
       gs_result TYPE ty_s_result.                      " 출력용 Work Area

DATA : gv_from TYPE sflight-fldate,                     " 조회 시작일 (입력 연도 01월 01일)
       gv_to   TYPE sflight-fldate.                     " 조회 종료일 (입력 연도 12월 31일)

DATA : go_salv    TYPE REF TO cl_salv_table,            " SALV 객체 (참조 변수)
       go_columns TYPE REF TO cl_salv_columns_table.    " SALV 컬럼 전체 관리 객체

*&---------------------------------------------------------------------*
*& 2. Selection Screen
*&---------------------------------------------------------------------*
SELECT-OPTIONS : so_car FOR gs_raw-carrid.              " Airline : 범위 입력 (비워두면 전체 항공사)
PARAMETERS     : pa_year TYPE gjahr OBLIGATORY.         " Year : 단일 입력 (GJAHR = 4자리 연도 타입)

*&---------------------------------------------------------------------*
*& 3. 초기값 세팅
*&---------------------------------------------------------------------*
INITIALIZATION.     " 선택 화면이 뜨기 전에 1회 실행 → 입력칸의 기본값을 세팅
  pa_year = sy-datum(4).                                " sy-datum(4) : 오늘 날짜(YYYYMMDD)의 앞 4자리 = 현재 연도

*&---------------------------------------------------------------------*
*& 4. 입력값 검증
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.  " Enter / F8 누를 때, 입력값 검증
  IF pa_year IS INITIAL.                                " 연도를 비우고 실행하면
    MESSAGE '연도를 입력해주세요.' TYPE 'E'.            " E 타입 : 선택 화면에 머물고 다음 단계로 진행 불가
  ENDIF.

*&---------------------------------------------------------------------*
*& 5. 본 로직
*&---------------------------------------------------------------------*
START-OF-SELECTION.     " 선택 화면에서 실행(F8)한 뒤 시작되는 본 처리

  " (1) 조회 기간 만들기 : 입력 연도의 1월 1일 ~ 12월 31일
  gv_from = pa_year && '0101'.                          " && : 문자열 연결 → 20260101
  gv_to   = pa_year && '1231'.                          " → 20261231

  " (2) 조회 : SFLIGHT + SCARR JOIN
  SELECT a~carrid b~carrname b~currcode a~fldate a~paymentsum
    INTO CORRESPONDING FIELDS OF TABLE gt_raw           " 이름이 같은 필드끼리만 담음
    FROM sflight AS a                                   " 항공편 테이블, 별칭 a
    JOIN scarr   AS b                                   " 항공사 테이블, 별칭 b (INNER JOIN)
      ON a~carrid = b~carrid                            " JOIN 키 : 항공사 ID
   WHERE a~carrid IN so_car                             " Select-Option(범위) → IN
     AND a~fldate BETWEEN gv_from AND gv_to.            " 입력 연도의 1년치 데이터만

  IF sy-subrc <> 0.                                     " sy-subrc <> 0 : 조회된 데이터 없음
    MESSAGE '조회되는 데이터가 없습니다.' TYPE 'S' DISPLAY LIKE 'E'.   " S 타입을 에러처럼 표시 (START-OF-SELECTION에서는 E 대신 사용)
    RETURN.                                             " 아래 로직을 실행하지 않고 종료
  ENDIF.

  " (3) 가공 : 항공편 1건씩 꺼내서 해당 '월' 컬럼에 금액을 넣고 COLLECT로 누적
  LOOP AT gt_raw INTO gs_raw.                           " 원본 테이블에서 한 줄씩 Work Area로 꺼냄
    CLEAR gs_result.                                    " 이전 행의 월 금액이 남지 않도록 반드시 초기화

    gs_result-carrid   = gs_raw-carrid.                 " Key 필드 복사
    gs_result-carrname = gs_raw-carrname.
    gs_result-currcode = gs_raw-currcode.

    CASE gs_raw-fldate+4(2).                            " fldate(YYYYMMDD)의 5번째 자리부터 2자리 = 월(MM), 오프셋은 0부터 셈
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
    "           숫자형 필드(m01 ~ m12)를 더하고, 없으면 새 행으로 추가
    " → 항공사별로 한 줄이 되고, 월별 금액이 자동으로 합산됨
  ENDLOOP.

  SORT gt_result BY carrid.                             " 항공사 ID 오름차순 정렬

  " (4) 출력 : SALV 메소드 사용 / cl_salv_table=>factory
  TRY.
      CALL METHOD cl_salv_table=>factory                " SALV 객체 생성
        IMPORTING
          r_salv_table = go_salv                        " 생성된 SALV 객체를 받음
        CHANGING
          t_table      = gt_result.                     " 출력할 Internal Table

      CALL METHOD go_salv->get_columns                  " 컬럼 전체 관리 객체 가져오기
        RECEIVING
          value = go_columns.

      " 컬럼 제목 변경 : M01 ~ M12 → 1월 ~ 12월 (서브루틴으로 12번 호출)
      PERFORM set_column USING go_columns 'M01' '1월'.
      PERFORM set_column USING go_columns 'M02' '2월'.
      PERFORM set_column USING go_columns 'M03' '3월'.
      PERFORM set_column USING go_columns 'M04' '4월'.
      PERFORM set_column USING go_columns 'M05' '5월'.
      PERFORM set_column USING go_columns 'M06' '6월'.
      PERFORM set_column USING go_columns 'M07' '7월'.
      PERFORM set_column USING go_columns 'M08' '8월'.
      PERFORM set_column USING go_columns 'M09' '9월'.
      PERFORM set_column USING go_columns 'M10' '10월'.
      PERFORM set_column USING go_columns 'M11' '11월'.
      PERFORM set_column USING go_columns 'M12' '12월'.

      CALL METHOD go_columns->set_optimize              " 컬럼 너비를 내용에 맞춰 자동 조절
        EXPORTING
          value = abap_true.

      CALL METHOD go_salv->if_salv_gui_om_table_action~display.    " 화면 출력

    CATCH cx_salv_msg.                                  " SALV 객체 생성 실패 시
  ENDTRY.

*&---------------------------------------------------------------------*
*& 6. Subroutine
*&---------------------------------------------------------------------*
*& Form set_column : 컬럼 1개의 제목과 화폐단위 기준 컬럼을 설정
*&---------------------------------------------------------------------*
FORM set_column USING po_columns TYPE REF TO cl_salv_columns_table   " [입력] SALV 컬럼 전체 관리 객체
                      pv_colname TYPE c                              " [입력] 컬럼명 (예 : 'M01')
                      pv_text    TYPE c.                             " [입력] 표시할 제목 (예 : '1월')
  " TYPE c (길이 미지정) : 'M01', '10월'처럼 길이가 다른 문자열을 모두 받을 수 있음

  DATA : lo_column  TYPE REF TO cl_salv_column,         " 컬럼 1개 객체 (Local)
         lv_colname TYPE lvc_fname,                     " get_column에 넘길 컬럼명 타입
         lv_text_s  TYPE scrtext_s,                     " 짧은 제목 (10자)
         lv_text_m  TYPE scrtext_m,                     " 중간 제목 (20자)
         lv_text_l  TYPE scrtext_l.                     " 긴 제목 (40자)

  lv_colname = pv_colname.                              " 메소드가 요구하는 타입으로 옮겨 담기
  lv_text_s  = pv_text.
  lv_text_m  = pv_text.
  lv_text_l  = pv_text.

  TRY.
      CALL METHOD po_columns->get_column                " 컬럼명으로 컬럼 1개 객체 가져오기
        EXPORTING
          columnname = lv_colname
        RECEIVING
          value      = lo_column.

      " SALV는 컬럼 너비에 따라 Short / Medium / Long 중 하나를 표시하므로 세 가지 모두 지정
      CALL METHOD lo_column->set_short_text  EXPORTING value = lv_text_s.
      CALL METHOD lo_column->set_medium_text EXPORTING value = lv_text_m.
      CALL METHOD lo_column->set_long_text   EXPORTING value = lv_text_l.

      " 금액 필드는 화폐단위 기준을 알려줘야 소수점이 맞게 표시됨 (예 : JPY는 소수점 없음)
      CALL METHOD lo_column->set_currency_column
        EXPORTING
          value = 'CURRCODE'.

    CATCH cx_salv_not_found cx_salv_data_error.         " 컬럼명을 못 찾음 / 화폐 컬럼 설정 오류
  ENDTRY.

ENDFORM.
