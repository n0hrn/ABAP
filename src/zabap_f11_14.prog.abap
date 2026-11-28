*&---------------------------------------------------------------------*
*& Report ZABAP_F11_14
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zabap_f11_14.

* Internal Table & Work Area(Structure Variable)
DATA : gt_flights TYPE bc400_t_flights,   "" Internal Table
       gs_flight  TYPE bc400_s_flight.    "" Work Area


* Work Area에 데이터 할당
gs_flight-carrid = 'AA'.
gs_flight-connid = '0017'.
gs_flight-fldate = '20261014'.
gs_flight-seatsmax = 300.
gs_flight-seatsocc = 200.
gs_flight-percentage = gs_flight-seatsocc / gs_flight-seatsmax * 100.

* Internal Table(배열 변수)에 1건 추가.
APPEND gs_flight TO gt_flights.

gs_flight-carrid = 'LH'.
gs_flight-connid = '0400'.
gs_flight-fldate = '20261102'.
gs_flight-seatsmax = 350.
gs_flight-seatsocc = 150.
gs_flight-percentage = gs_flight-seatsocc / gs_flight-seatsmax * 100.

* Internal Table(배열 변수)에 1건 추가.
APPEND gs_flight TO gt_flights.

* Internal Table(배열 변수)에 1건 추가.
APPEND gs_flight TO gt_flights.

gs_flight-carrid = 'LH'.
gs_flight-connid = '0400'.
gs_flight-fldate = '20261102'.
gs_flight-seatsmax = 350.
gs_flight-seatsocc = 150.
gs_flight-percentage = gs_flight-seatsocc / gs_flight-seatsmax * 100.

* Internal Table(배열 변수)에 1건 추가.
APPEND gs_flight TO gt_flights.

gs_flight-carrid = 'AZ'.
gs_flight-connid = '0155'.
gs_flight-fldate = '20261119'.
gs_flight-seatsmax = 250.
gs_flight-seatsocc = 250.
gs_flight-percentage = gs_flight-seatsocc / gs_flight-seatsmax * 100.

* Internal Table(배열 변수)에 1건 추가.
INSERT gs_flight INTO TABLE gt_flights.

* Work Area에 데이터 할당
gs_flight-carrid = 'DL'.
gs_flight-connid = '0555'.
gs_flight-fldate = '20261015'.
gs_flight-seatsmax = 300.
gs_flight-seatsocc = 200.
gs_flight-percentage = gs_flight-seatsocc / gs_flight-seatsmax * 100.

INSERT gs_flight INTO gt_flights INDEX 2.

* Internal Table에서 1건의 데이터를 READ - INDEX Access
READ TABLE gt_flights INTO gs_flight INDEX 1.

* Internal Table에서 1건의 데이터를 READ - KEY Access
* Internal Table의 Key Component 전체가 있어야 함
READ TABLE gt_flights INTO gs_flight WITH TABLE KEY carrid = 'AA'
                                                    connid = '0017'
                                                    fldate = '20261014'.
* Internal Table에서 1건의 데이터를 READ - KEY Access
* Internal Table의 Key Component 일부만 있어도 됨
READ TABLE gt_flights INTO gs_flight WITH KEY carrid = 'LH'.

* Internal Table 데이터 변경
gs_flight-connid = '0402'.
gs_flight-connid = 90.
*MODIFY gt_flights FROM gs_flight INDEX sy-tabix.
*MODIFY gt_flights FROM gs_flight INDEX 1.
*MODIFY gt_flights FROM gs_flight INDEX 1
*  TRANSPORTING connid seatsmax.
MODIFY gt_flights FROM gs_flight INDEX sy-tabix
  TRANSPORTING connid percentage.

** Internal Table 1건 삭제 - INDEX Access
*DELETE gt_flights INDEX 4.

* Internal table 1건 삭제. - key access.
*DELETE GT_FLIGHTS
*  WHERE CARRID = 'LH'
*    AND CONNID = '0017'
*    AND FLDATE = '20261014'.

* Internal Table 데이터 정렬
SORT gt_flights BY percentage DESCENDING.

* Clear Work Area || Table
*CLEAR gs_flight.
CLEAR gs_flight-percentage.
CLEAR gt_flights.

** Internal Table 전체 데이터 화면에 표시.
* Loop at gt_flights INTO gs_flight.
** Internal table index access. 2번째 ~ 4번째 데이터까지.
* LOOP AT gt_flights INTO gs_flight FROM 2 TO 4.
** Internal table INDEX access. 3번째 마지막 데이터까지.
* LOOP AT gt_flights INTO gs_flight FROM 3.
** Internal table index access. 1번째 3번째 데이터까지.
* LOOP AT gt_flights INTO gs_flight TO 3.
** Internal table key access. carrid 데이터가 'LH'.
* LOOP AT GT_FLIGHTS INTO GS_FLIGHT WHERE carrid = 'LH'.
** Internal table key access. carrid = 'AA' 또는 'LH'.
* LOOP AT gt_flights INTO gs_flight WHERE carrid = 'AA' OR carrid = 'LH'
** Internal table key access. carrid 'LH' & connid '0402'.
* LOOP AT gt_flights INTO gs_flight WHERE CARRID = 'LH' AND CONNID = '0402'.
** Internal table key access. connid '0017'.
*  WHERE CONNID = '0017'.
LOOP AT gt_flights INTO gs_flight.
  WRITE :/ sy-tabix,
           gs_flight-carrid,
           gs_flight-connid,
           gs_flight-fldate,
           gs_flight-seatsmax,
           gs_flight-seatsocc,
           gs_flight-percentage, '%'.
ENDLOOP.


IF sy-subrc = 0.

ENDIF.
