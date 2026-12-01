*&---------------------------------------------------------------------*
*& Report ZPROG_BASIC_F_11
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zprog_basic_f11 MESSAGE-ID zbasic_msg_f_11.     " MESSAGE-ID : 메시지 클래스 지정 → MESSAGE e000. 처럼 클래스명 생략 가능
*&-Readme--------------------------------------------------------------*
*& Program     : ZPROG_CL5_T14_005
*& Title       : ABAP1_시험직전_실습문제
*&---------------------------------------------------------------------*
*& Description : CL6 ABAP 시험직전 실습문제
*&---------------------------------------------------------------------*
*& Author      : 노현민
*& Created     : 2026.11.28
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& 1. 타입 / 데이터 선언
*&---------------------------------------------------------------------*
* Global Structure ZBS_FLIGHT_F_11을 INCLUDE TYPE으로 참조하는 Flat Structure Type 선언
* INCLUDE TYPE은 체인(:)에 넣지 않고 독립 문장으로 작성해야 필드가 최상위로 펼쳐짐 (Nested 방지)
TYPES : BEGIN OF ts_flight.
          INCLUDE TYPE zbs_flight_f_11.                 " Global Structure의 모든 필드(CARRID ~ SEATS_REMAIN)를 그대로 포함
TYPES :   status TYPE char10,                           " 추가 필드 : 잔여 좌석 상태 텍스트 (CHAR 10)
        END OF ts_flight.

* Select-Option(fldate[])의 Body(SIGN / OPTION / LOW / HIGH)를 FORM 파라미터로 받기 위한 Range Table Type
TYPES : tr_fldate TYPE RANGE OF ts_flight-fldate.       " FORM data_check, get_data의 p_fldate 타입

* 결과 Internal Table을 FORM 파라미터(CHANGING)로 받기 위한 Table Type
TYPES : tt_flight TYPE TABLE OF ts_flight.              " FORM get_data의 p_flight 타입

DATA : gt_flight TYPE TABLE OF ts_flight,               " 결과 출력용 Internal Table (Global)
       gs_flight TYPE ts_flight.                        " SELECT-OPTIONS fldate 선언용 (FOR 뒤에는 변수가 와야 함)

*&---------------------------------------------------------------------*
*& 2. Selection Screen
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-001.    " 프레임 블록 시작, 제목은 Text Element 001
  PARAMETERS : pa_carr TYPE s_carr_id,                     " 항공사 ID (단일 값 입력)
               pa_conn TYPE s_conn_id.                     " 항공편 번호 (단일 값 입력)
  SELECT-OPTIONS so_date FOR gs_flight-fldate.             " 비행일자 (범위 입력) → Header Line + Body(fldate[]) 구조
SELECTION-SCREEN END OF BLOCK b01.                      " 프레임 블록 끝

*&---------------------------------------------------------------------*
*& 3. ABAP Event : Subroutine 실행부는 Actual Parameter
*&---------------------------------------------------------------------*
INITIALIZATION.     " 선택 화면이 뜨기 전, 초기값 세팅 (1회)
  pa_carr = 'LH'.                                        " 항공사 기본값
  pa_conn = '0400'.                                      " 항공편 번호 기본값

  so_date-sign   = 'I'.                                  " I : Include (포함)
  so_date-option = 'BT'.                                 " BT : Between (LOW ~ HIGH 범위)
  so_date-low    = '20260531'.                           " 시작일 (DATS 내부 형식 YYYYMMDD)
  so_date-high   = '20270619'.                           " 종료일
  APPEND so_date.                                        " 항시 APPEND. Header Line 값을 Body에 추가해야 화면에 표시됨

AT SELECTION-SCREEN.  " Enter / F8 누를 때, 입력값 검증
  PERFORM input_check USING pa_carr pa_conn.              " 1차 검증 : 필수 입력값 확인
  PERFORM data_check  USING pa_carr pa_conn so_date[].     " 2차 검증 : 조회 데이터 존재 여부 (fldate[] : Select-Option의 Body만 전달)

START-OF-SELECTION.   " 실행 후, 본 로직 수행 (조회, 출력)
  PERFORM get_data USING    pa_carr pa_conn so_date[]      " USING 으로 조회 조건(입력)을 넘기고
                   CHANGING gt_flight.                  " CHANGING 으로 결과 Internal Table을 받음 (FORM 안에서 채워짐)

  IF gt_flight IS NOT INITIAL.
    cl_demo_output=>display( gt_flight ).                 " Internal Table 출력 Method (호출부 아래에서 출력)
  ENDIF.
*&---------------------------------------------------------------------*
*& 4. Subroutine
*&---------------------------------------------------------------------*
*& Form input_check : CARRID, CONNID 중 하나라도 비어 있으면 에러
*&---------------------------------------------------------------------*
FORM input_check USING p_carrid TYPE s_carr_id          " Formal Parameter : 항공사 ID
                       p_connid TYPE s_conn_id.         " Formal Parameter : 항공편 번호

  IF p_carrid IS INITIAL OR p_connid IS INITIAL.        " OR 조건 : 둘 중 하나라도 값이 없으면 참
    MESSAGE e000(zbasic_msg_f_11).                      " E 타입 : 에러 메시지, 선택 화면에 머물고 다음 단계로 진행 불가
  ENDIF.                                                " 첫 줄에 MESSAGE-ID를 추가했으므로 e000. 까지만 써도 됨
ENDFORM.

*&---------------------------------------------------------------------*
*& Form data_check : 입력 조건에 맞는 데이터가 SFLIGHT에 1건이라도 있는지 확인
*&---------------------------------------------------------------------*
FORM data_check USING p_carrid TYPE s_carr_id           " Formal Parameter : 항공사 ID
                      p_connid TYPE s_conn_id           " Formal Parameter : 항공편 번호
                      p_fldate TYPE tr_fldate.          " Formal Parameter : 비행일자 Range Table (fldate[])

  DATA lv_carrid TYPE s_carr_id.                        " 존재 확인용 Local Variable (이 FORM 안에서만 사용)

  SELECT SINGLE carrid                                  " 존재 여부만 확인하므로 컬럼 1개만 읽음
    FROM sflight                                        " DB 테이블 SFLIGHT 조회
    INTO lv_carrid
    WHERE carrid = p_carrid                             " Parameter(단일 값) → =
      AND connid = p_connid
      AND fldate IN p_fldate.                           " Select-Option(Range Table) → IN

  IF sy-subrc <> 0.                                     " sy-subrc = 0 : 찾음 / <> 0 : 데이터 없음
    MESSAGE e001.                                       " 조회 데이터 없음 에러 메시지 (E 타입 → 화면 유지)
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_data : SFLIGHT와 SCARR를 JOIN하여 조회 후, 잔여 좌석 / 상태를 채워서 반환
*&---------------------------------------------------------------------*
FORM get_data USING p_carrid TYPE s_carr_id             " [입력] 항공사 ID
                    p_connid TYPE s_conn_id             " [입력] 항공편 번호
                    p_fldate TYPE tr_fldate             " [입력] 비행일자 Range Table
           CHANGING p_flight TYPE tt_flight.            " [결과] 호출부의 gt_flight와 같은 테이블을 가리킴 (Call by Reference)

  DATA ls_flight TYPE ts_flight.                        " LOOP용 Work Area (Local Variable)

  SELECT a~carrid a~connid b~carrname a~fldate a~price a~currency a~seatsmax a~seatsocc
    INTO CORRESPONDING FIELDS OF TABLE p_flight         " 이름이 같은 필드끼리만 담음 (SEATS_REMAIN, STATUS는 이후 LOOP에서 채움)
    FROM sflight AS a                                   " 별칭 a
    JOIN scarr AS b                                     " 별칭 b, INNER JOIN으로 항공사명(CARRNAME)을 가져옴
      ON a~carrid = b~carrid                            " JOIN 키 : 두 테이블을 잇는 CARRID
    WHERE a~carrid = p_carrid                           " 입력 조건은 WHERE에 작성
      AND a~connid = p_connid
      AND a~fldate IN p_fldate.

  LOOP AT p_flight INTO ls_flight.                      " 한 줄씩 Work Area로 꺼냄
    ls_flight-seats_remain = ls_flight-seatsmax - ls_flight-seatsocc.     " 잔여 좌석 = 최대 좌석 - 예약 좌석

    IF ls_flight-seats_remain = 0.                      " 잔여 0석
      ls_flight-status = '매진'.
    ELSEIF ls_flight-seats_remain < 10.                 " 1 ~ 9석
      ls_flight-status = '매진임박'.
    ELSEIF ls_flight-seats_remain < 30.                 " 10 ~ 29석
      ls_flight-status = '보통'.
    ELSE.                                               " 30석 이상
      ls_flight-status = '여유'.
    ENDIF.

    MODIFY p_flight FROM ls_flight TRANSPORTING seats_remain status.      " 수정한 Work Area를 현재 LOOP 중인 행에 반영
  ENDLOOP.
ENDFORM.
