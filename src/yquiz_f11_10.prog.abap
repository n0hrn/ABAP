*&---------------------------------------------------------------------*
*& Report YQUIZ_F11_10
*&---------------------------------------------------------------------*
*&*&*& Program     : YQUIZ_F11_10
*& Title       : Travel Agency Booking Data
*&---------------------------------------------------------------------*
*& Description : 여행사별 예약 데이터 조회 프로그램
*&---------------------------------------------------------------------*
*& Author      : 노현민
*& Created     : 2026.12.01
*&---------------------------------------------------------------------*
REPORT yquiz_f11_10 MESSAGE-ID zmessage_f11.
*&---------------------------------------------------------------------*
*& 1. Data Declare
*&---------------------------------------------------------------------*
DATA : gt_output TYPE TABLE OF yagency_book_f11,
       gs_output LIKE LINE OF gt_output.

* DB에서 가져올 원본 데이터
DATA : BEGIN OF gs_data,
         agencynum  TYPE sbook-agencynum,
         name       TYPE stravelag-name,
         class      TYPE sbook-class,
         custtype   TYPE sbook-custtype,
         fldate     TYPE sbook-fldate,
         order_date TYPE sbook-order_date,
       END OF gs_data,
       gt_data LIKE TABLE OF gs_data.

* 연도 처리방법 1
DATA : gv_from  TYPE sy-datum,
       gv_to    TYPE sy-datum,
       gv_name  TYPE string,
       gv_fname TYPE string.

* 연도 처리방법 2
DATA gv_year TYPE string.

FIELD-SYMBOLS : <fs_comp> TYPE any.
*&---------------------------------------------------------------------*
*& 2. SELECTION-SCREEN
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-001.
  SELECT-OPTIONS so_agnmb FOR gs_output-agencynum.
  PARAMETERS : pa_year LIKE sy-datum(4),
               pa_name LIKE gs_output-name LOWER CASE.
SELECTION-SCREEN END OF BLOCK b01.

*&---------------------------------------------------------------------*
*& 3. ABAP Event
*&---------------------------------------------------------------------*
INITIALIZATION.
  pa_year = sy-datum(4).

AT SELECTION-SCREEN.
  PERFORM input_check.

START-OF-SELECTION.
  PERFORM get_data.
  PERFORM calc_data.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(go_salv)
                              CHANGING  t_table      = gt_output ).

      go_salv->get_columns( )->set_optimize( 'X' ).

      go_salv->display( ).
    CATCH cx_salv_msg.
      MESSAGE 'ALV 생성 오류' TYPE 'I'.
  ENDTRY.

*&---------------------------------------------------------------------*
*& Subroutine
*&---------------------------------------------------------------------*
*& Form input_check : 입력값 검증
*&   1) 년도 미입력                   → e011 '년도를 입력하여 주세요!'
*&   2) 여행사 이름 4자리 미만         → e012 'Travel agency name은 4자 이상...'
*&   3) 입력한 년도에 예약 데이터 없음 → e013 '&1년도의 데이터가 존재하지 않습니다!'
*&---------------------------------------------------------------------*
FORM input_check.
* 데이터 존재 여부만 확인할 용도의 지역 변수 (값 자체는 사용하지 않음)
  DATA lv_bookid TYPE sbook-bookid.

* ---------------------------------------------------------------------
* 1) 년도 필수 입력 체크
*    IS INITIAL : 변수가 초기값(문자형이면 공백)인지 확인 = 아무것도 입력 안 함
* ---------------------------------------------------------------------
  IF pa_year IS INITIAL.
    MESSAGE e011.
  ENDIF.

* ---------------------------------------------------------------------
* 2) 여행사 이름 길이 체크
*    - 이름은 선택 입력이므로 '입력했을 때만' 검사 (IS NOT INITIAL)
*    - strlen( ) : 뒤쪽 공백을 제외한 실제 글자 수를 돌려줌
*    - 'Hap' 처럼 3글자 이하면 에러
* ---------------------------------------------------------------------
  IF pa_name IS NOT INITIAL AND strlen( pa_name ) < 4.
    MESSAGE e012.
  ENDIF.

* ---------------------------------------------------------------------
* 조회 조건 값 만들기 (여기서 만든 값을 get_data 에서도 그대로 사용)
*  - && : 문자열 연결 연산자
*  - gv_from : '2026' && '0101' → 20260101 (그 해 첫날)
*  - gv_to   : '2026' && '1231' → 20261231 (그 해 마지막 날)
*    → FLDATE 가 8자리 날짜라서 4자리 년도와 바로 비교할 수 없기 때문에 범위로 만든다.
*  - gv_name : '%' && 'Happy' && '%' → '%Happy%'
*    → LIKE 에서 % 는 '아무 문자열이나 0글자 이상' 이라는 뜻 = '포함' 검색
*    → 이름을 입력 안 했으면 '%%' 가 되어 모든 이름이 조회된다.
* ---------------------------------------------------------------------
  gv_from = pa_year && '0101'.
  gv_to   = pa_year && '1231'.
  gv_name = '%' && pa_name && '%'.

* ---------------------------------------------------------------------
* 3) 해당 년도 데이터 존재 여부 체크
*    - SELECT SINGLE : 조건에 맞는 데이터 '1건만' 읽는다.
*      전체 데이터를 다 가져올 필요 없이 '있냐 없냐'만 알면 되므로 가볍다.
*    - SBOOK(a) 와 STRAVELAG(b) 를 여행사 번호로 JOIN
*    - 예약 취소 건(CANCELLED = 'X')은 실제 결과에서도 빠지므로 여기서도 제외
* ---------------------------------------------------------------------
  SELECT SINGLE a~bookid
    INTO lv_bookid
    FROM sbook AS a
    JOIN stravelag AS b ON a~agencynum = b~agencynum
    WHERE b~agencynum IN so_agnmb               " 입력한 여행사 번호 범위
      AND a~fldate BETWEEN gv_from AND gv_to    " 입력한 년도의 1/1 ~ 12/31
      AND a~cancelled <> 'X'.                   " 취소되지 않은 예약만
* ---------------------------------------------------------------------
* 연도 조회조건 다른방법
* ---------------------------------------------------------------------
** 조회 조건 값 만들기
*  gv_year = pa_year && '%'.
** 해당 년도 데이터 존재 여부 체크
*  SELECT COUNT( * )
*    FROM sbook
*    WHERE fldate LIKE gv_year.

* ---------------------------------------------------------------------
* sy-subrc : 직전 SELECT 결과 코드. 0 = 찾음 / 0 이 아님 = 못 찾음
* 못 찾았으면 e013 메시지의 &1 자리에 pa_year 를 넣어서 출력 → '2025년도의 데이터가...'
  IF sy-subrc <> 0.
    MESSAGE e013 WITH pa_year.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_data : 조건에 맞는 예약 원본 데이터 조회
*&   - 결과 : gt_data 에 예약 1건당 1행씩 저장 (아직 집계 전)
*&---------------------------------------------------------------------*
FORM get_data.
* - SELECT 할 컬럼 : 집계에 필요한 6개만 지정
* - INTO CORRESPONDING FIELDS OF TABLE : 컬럼 이름과 같은 이름의 필드에 자동으로 매핑
* - AS a / AS b : 테이블 별칭. a~필드 / b~필드 로 어느 테이블 필드인지 구분
  SELECT a~agencynum b~name a~class a~custtype a~fldate a~order_date
    INTO CORRESPONDING FIELDS OF TABLE gt_data
    FROM sbook AS a
    JOIN stravelag AS b ON a~agencynum = b~agencynum   " 예약의 여행사번호 = 여행사 테이블 번호
    WHERE b~agencynum IN so_agnmb               " 여행사 번호 조건 (미입력 시 전체)
      AND a~fldate BETWEEN gv_from AND gv_to    " 입력 년도에 출발하는 예약
      AND b~name LIKE gv_name                   " 여행사 이름 포함 검색 (미입력 시 전체)
      AND a~cancelled <> 'X'.                   " 예약 취소 건 제외
ENDFORM.

*&---------------------------------------------------------------------*
*& Form calc_data : 여행사별 집계
*&   - gt_data(예약 1건 = 1행) → gt_output(여행사 1개 = 1행) 으로 합친다.
*&
*&   [COLLECT 동작 원리]
*&   - COLLECT gs_output INTO gt_output 을 하면
*&     문자형 필드(AGENCYNUM, NAME)가 같은 행이 이미 있으면 → 숫자 필드끼리 더하고
*&     없으면 → 새 행으로 추가한다.
*&   - 그래서 해당하는 건수 필드에 1을 넣고 COLLECT 하면 = 1건씩 카운트가 쌓인다.
*&   - Structure의 건수 필드가 INT4(숫자)라서 가능. 문자형이면 키로 취급되어 집계가 깨진다.
*&---------------------------------------------------------------------*
FORM calc_data.
* ---------------------------------------------------------------------
* 1단계 : 예약 1건씩 돌면서 해당 항목에 1을 세팅하고 COLLECT
* ---------------------------------------------------------------------
  LOOP AT gt_data INTO gs_data.

*   COLLECT 의 키가 되는 필드 (같은 여행사끼리 묶이는 기준)
    gs_output-agencynum = gs_data-agencynum.
    gs_output-name      = gs_data-name.

*   전체 예약 건수 : 예약 1건마다 무조건 +1
    gs_output-totalcnt  = 1.

*   좌석 Class별 예약 건수 : 해당 등급 필드에만 1
    CASE gs_data-class.
      WHEN 'Y'. gs_output-ecoseatcnt = 1.   " Economy
      WHEN 'C'. gs_output-bizseatcnt = 1.   " Business
      WHEN 'F'. gs_output-fstseatcnt = 1.   " First
    ENDCASE.

*   고객 Type별 예약 건수 : 해당 타입 필드에만 1
    CASE gs_data-custtype.
      WHEN 'P'. gs_output-prvcustcnt = 1.   " Private (개인 고객)
      WHEN 'B'. gs_output-bizcustcnt = 1.   " Business (기업 고객)
    ENDCASE.

*   월별 예약 건수 (출발일 기준)
*    - fldate+4(2) : YYYYMMDD 에서 4번째 위치부터 2자리 = MM (월)
*      예) 20260611 → '06' → 6월 필드에 1
*    CASE gs_data-fldate+4(2).
*      WHEN '01'.
*        gs_output-janbookcnt = 1.
*      WHEN '02'.
*        gs_output-febbookcnt = 1.
*      WHEN '03'.
*        gs_output-marbookcnt = 1.
*      WHEN '04'.
*        gs_output-aprbookcnt = 1.
*      WHEN '05'.
*        gs_output-maybookcnt = 1.
*      WHEN '06'.
*        gs_output-junbookcnt = 1.
*      WHEN '07'.
*        gs_output-julbookcnt = 1.
*      WHEN '08'.
*        gs_output-augbookcnt = 1.
*      WHEN '09'.
*        gs_output-sepbookcnt = 1.
*      WHEN '10'.
*        gs_output-octbookcnt = 1.
*      WHEN '11'.
*        gs_output-novbookcnt = 1.
*      WHEN '12'.
*        gs_output-decbookcnt = 1.
*    ENDCASE.

*  gv_fname = 'gs_output-mon' && gs_data-fldate+4(2).
*  ASSIGN (gv_fname) TO <fs_comp>.
*  <fs_comp> = 1.

*   예약일 ~ 출발일 일수 (COLLECT 로 여행사별 합계가 쌓임)
    gs_output-bookdatavg = gs_data-fldate - gs_data-order_date.

*   같은 여행사 행이 있으면 숫자 필드끼리 더하고, 없으면 새 행 추가
    COLLECT gs_output INTO gt_output.

*   다음 예약 처리 전에 Work Area 초기화
*   (안 하면 이전 예약에서 세팅한 1이 남아서 다음 COLLECT 때 잘못 더해진다)
    CLEAR gs_output.
  ENDLOOP.

* ---------------------------------------------------------------------
* 2단계 : 여행사별 예약 평균 일수 계산
*   평균 = (각 예약의 '출발일 - 예약일' 합계) / 전체 예약 건수
*   - 날짜형(D) 끼리 빼면 두 날짜 사이의 '일수'가 정수로 나온다.
*     예) 20260611 - 20260303 = 100 (일)
* ---------------------------------------------------------------------
  LOOP AT gt_output INTO gs_output.        " 여행사 1개씩

*   합계 / 건수 = 평균 → BOOKDATAVG(소수 2자리)에 저장
    gs_output-bookdatavg = gs_output-bookdatavg / gs_output-totalcnt.

*   LOOP ... INTO 는 복사본(gs_output)을 수정한 것이므로
*   MODIFY 로 현재 행(gt_output)에 다시 반영해야 실제 테이블이 바뀐다.
    MODIFY gt_output FROM gs_output.
  ENDLOOP.

* 여행사 번호 오름차순 정렬 → ALV 에 번호 순으로 출력
  SORT gt_output BY agencynum.
ENDFORM.
