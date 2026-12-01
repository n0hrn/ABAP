*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_08
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_08.

*&---------------------------------------------------------------------*
*& Program     : ZQUIZ_F11_08
*& Title       : 고객별 예약 건수 및 등급 조회
*&---------------------------------------------------------------------*
*& Description :
*&   - SCUSTOM(고객정보)과 SBOOK(예약정보)을 JOIN하여 고객별 예약 건수를 집계
*&   - 취소한 예약은 제외하고, 예약 건수에 따라 고객 등급(GRADE)을 부여
*&   - 예약 건수 10건 이상 : P / 5건 이상 9건 이하 : G / 4건 이하 : S
*& Input       :
*&   - SO_ID : 고객번호 범위 (기본값 1 ~ 50)
*&   - SO_DT : 비행일 범위 (기본값 현재 연도 1월 1일 ~ 12월 31일)
*& Output      :
*&   - ID / NAME / BOOKCNT / GRADE / POSTCODE / CITY / COUNTRY /
*&     STREET / TELEPHONE / CUSTTYPE (고객 1명당 1행)
*& Table       : SCUSTOM, SBOOK
*& Author      : 노현민
*& Created     : 2026.11.29
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& 1. 타입 / 데이터 선언
*&---------------------------------------------------------------------*
* 출력용 Local Structure Type 선언 (출력 컬럼 순서와 동일하게 필드를 나열)
* 마지막 줄의 콤마(,)로 이어서 Table Type(ty_t_cust)도 한 번에 선언 (체인 문법)
TYPES : BEGIN OF ty_s_cust,
          id        TYPE scustom-id,                    " 고객번호 (SCUSTOM 필드 참조)
          name      TYPE scustom-name,                  " 고객명
          bookcnt   TYPE int4,                          " 예약 건수 (SELECT의 COUNT 결과를 담음)
          grade     TYPE char1,                         " 고객 등급 (P / G / S) → 아래 LOOP에서 채움
          postcode  TYPE scustom-postcode,              " 우편번호
          city      TYPE scustom-city,                  " 도시
          country   TYPE scustom-country,               " 국가
          street    TYPE scustom-street,                " 주소
          telephone TYPE scustom-telephone,             " 전화번호
          custtype  TYPE scustom-custtype,              " 고객 유형
        END OF ty_s_cust, ty_t_cust TYPE TABLE OF ty_s_cust.    " ty_s_cust : 한 줄의 구조 / ty_t_cust : 그 줄들의 테이블 타입

DATA : gs_customer TYPE ty_s_cust,                      " Work Area : LOOP에서 한 행씩 꺼내서 가공할 때 사용
       gt_customer TYPE ty_t_cust,                      " 결과 출력용 Internal Table
       gs_search   TYPE sbook.                          " SELECT-OPTIONS 선언용 (FOR 뒤에는 변수가 와야 하므로 SBOOK 구조의 변수 선언)

*&---------------------------------------------------------------------*
*& 2. Selection Screen
*&---------------------------------------------------------------------*
SELECT-OPTIONS : so_id FOR gs_search-customid,          " 고객번호 범위 입력 (SBOOK-CUSTOMID 기준)
                 so_dt FOR gs_search-fldate.            " 비행일 범위 입력 (SBOOK-FLDATE 기준)
" Select-Option : 범위 입력값 → Header Line + Body(Table) 구조를 가진 Range Table
" 컬럼은 SIGN / OPTION / LOW / HIGH 로 구성

*&---------------------------------------------------------------------*
*& 3. 초기값 세팅
*&---------------------------------------------------------------------*
INITIALIZATION.     " 선택 화면이 뜨기 전에 1회 실행 → 입력칸의 기본값을 세팅
  " 고객번호 : 1 ~ 50
  so_id-sign   = 'I'.                                   " I : Include (조건에 포함)
  so_id-option = 'BT'.                                  " BT : Between (LOW ~ HIGH 범위)
  so_id-low    = '1'.                                   " 시작값 (NUMC 필드라서 자동으로 00000001로 변환됨)
  so_id-high   = '50'.                                  " 끝값
  APPEND so_id.                                         " Header Line 값을 Body에 추가해야 화면에 표시됨

  " 비행일 : 현재 연도 기준 첫째 날 ~ 마지막 날
  so_dt-sign   = 'I'.
  so_dt-option = 'BT'.
  so_dt-high   = sy-datum(4) && '1231'.                 " sy-datum(4) : 오늘 날짜(YYYYMMDD)의 앞 4자리(연도), && : 문자열 연결 → 올해 12월 31일
  so_dt-low    = sy-datum(4) && '0101'.                 " 올해 1월 1일
  APPEND so_dt.

*&---------------------------------------------------------------------*
*& 4. 본 로직
*&---------------------------------------------------------------------*
START-OF-SELECTION.     " 선택 화면에서 실행(F8)한 뒤 시작되는 본 처리

  " (1) 조회 : 고객별 예약 건수를 집계해서 Internal Table에 담기
  SELECT a~id a~name COUNT( * ) AS bookcnt a~postcode a~city a~country a~street a~telephone a~custtype
    " COUNT( * ) : 묶인 그룹의 행 개수 = 예약 건수 / AS bookcnt : 결과 이름을 구조체 필드명과 맞춤
    INTO CORRESPONDING FIELDS OF TABLE gt_customer      " 이름이 같은 필드끼리만 담음 (GRADE는 SELECT에 없으므로 비어 있음)
    FROM scustom AS a                                   " 고객 테이블, 별칭 a
    JOIN sbook   AS b                                   " 예약 테이블, 별칭 b (JOIN = INNER JOIN → 예약이 있는 고객만 조회)
      ON a~id = b~customid                              " JOIN 키 : 고객번호 (SCUSTOM-ID = SBOOK-CUSTOMID)
   WHERE b~customid IN so_id                            " 입력한 고객번호 범위
     AND b~fldate IN so_dt                              " 입력한 비행일 범위 (Select-Option → IN)
     AND b~cancelled = ''                                 " 취소하지 않은 예약만 (CANCELLED 필드가 공백인 건)
    GROUP BY a~id a~name a~postcode a~city a~country a~street a~telephone a~custtype
    " 고객 1명당 1행으로 묶음 / 집계 함수(COUNT)를 쓰면 집계가 아닌 컬럼은 전부 GROUP BY에 적어야 함
    ORDER BY a~id ASCENDING.                            " 고객번호 오름차순 정렬

  " (2) 가공 : 예약 건수에 따라 등급(GRADE) 판정
  LOOP AT gt_customer INTO gs_customer.                 " Internal Table에서 한 행씩 Work Area로 꺼냄
    IF gs_customer-bookcnt < 5.                         " 4건 이하
      gs_customer-grade = 'S'.
    ELSEIF gs_customer-bookcnt < 10.                    " 5 ~ 9건
      gs_customer-grade = 'G'.
    ELSE.                                               " 10건 이상
      gs_customer-grade = 'P'.
    ENDIF.

    MODIFY gt_customer FROM gs_customer.                " 수정한 Work Area를 현재 LOOP 중인 행에 반영
  ENDLOOP.

  " (3) 출력
  cl_demo_output=>display( gt_customer ).               " Internal Table 출력 Method
