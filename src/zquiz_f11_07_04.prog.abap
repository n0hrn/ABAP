*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_07_ANSWER
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_07_04.

* DB 테이블
TYPES : BEGIN OF ts_data,
          carrid TYPE sbook-carrid,
          connid TYPE sbook-connid,
          smoker TYPE i,
        END OF ts_data.

* Output 할 데이터를 할당할 변수의 Data Type 선언
TYPES : BEGIN OF ts_output,
          carrid TYPE sbook-carrid,
          connid TYPE sbook-connid,
          smoker TYPE i,
          nonsmk TYPE i,
        END OF ts_output.

* DB Table에서 데이터를 Read한 데이터를 할당할 변수 (Internal Table & Work Area)
DATA : gt_data TYPE TABLE OF ts_data,
       gs_data LIKE LINE OF gt_data.

* Output 데이터를 할당할 변수 (Internal Table & Work Area)
DATA : gt_output TYPE TABLE OF ts_output,
       gs_output LIKE LINE OF gt_output.

DATA gv_fldate TYPE sbook-fldate.

* Selection Screen.
SELECT-OPTIONS : so_car FOR gs_data-carrid,
                 so_fdt FOR gv_fldate.

INITIALIZATION.
  so_car-sign   = 'I'.
  so_car-option = 'BT'.
  so_car-low    = 'DL'.
  so_car-high   = 'LH'.
  APPEND so_car.

  so_fdt-sign   = 'I'.
  so_fdt-option = 'BT'.
  so_fdt-high   = sy-datum(6) && '01'.
  so_fdt-high   = so_fdt-high - 1.
  so_fdt-low    = so_fdt-high(6) && '01'.
  APPEND so_fdt.

START-OF-SELECTION.
* DB Table에서 Data Read
* Aggregation Function 사용 - carrid, connid로 Grouping하여 흡연자 건수 구하기
  SELECT carrid connid COUNT( * )
    INTO TABLE gt_data
    FROM sbook
    WHERE carrid IN so_car
      AND fldate IN so_fdt
      AND smoker = 'X'
    GROUP BY carrid connid.

  MOVE-CORRESPONDING gt_data TO gt_output.

* DB Table에서 Data Read
* Aggregation Function 사용 - carrid, connid로 Grouping하여 흡연자 건수 구하기
  SELECT carrid connid COUNT( * )
    INTO TABLE gt_data
    FROM sbook
    WHERE carrid IN so_car
      AND fldate IN so_fdt
      AND smoker <> 'X'
    GROUP BY carrid connid.

* DB Table에서 읽은 데이터 반복 처리
  LOOP AT gt_output INTO gs_output.
    READ TABLE gt_data INTO gs_data WITH KEY carrid = gs_output-carrid
                                             connid = gs_output-connid.
    IF sy-subrc = 0.
      gs_output-nonsmk = gs_data-smoker.
      MODIFY gt_output FROM gs_output INDEX sy-tabix.
    ENDIF.
    CLEAR : gs_output, gs_data.
  ENDLOOP.

* 흡연자 데이터는 없고, 비흡연자 데이터만 존재하는 경우 처리 로직
  LOOP AT gt_data INTO gs_data.
    READ TABLE gt_output INTO gs_output WITH KEY carrid = gs_data-carrid
                                                 connid = gs_data-connid.
    IF sy-subrc <> 0.
      gs_output-carrid = gs_data-carrid.
      gs_output-connid = gs_data-connid.
      gs_output-nonsmk = gs_data-smoker.
      APPEND gs_output TO gt_output.
    ENDIF.
    CLEAR : gs_output, gs_data.
  ENDLOOP.

  SORT gt_output BY carrid connid.

  cl_demo_output=>display( gt_output ).
