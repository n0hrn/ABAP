*&---------------------------------------------------------------------*
*& Report ZQUIZ_F11_07_ANSWER
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zquiz_f11_07_03.

* DB 테이블
TYPES : BEGIN OF ts_data,
          carrid TYPE sbook-carrid,
          connid TYPE sbook-connid,
          smoker TYPE sbook-smoker,
        END OF ts_data.

* Output 할 데이터를 할당할 변수의 Data Type 선언
TYPES : BEGIN OF ts_output,
          carrid TYPE sbook-carrid,
          connid TYPE sbook-connid,
          smoker_cnt TYPE i,
          nonsmk_cnt TYPE i,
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
  SELECT carrid connid smoker
    INTO TABLE gt_data
    FROM sbook
    WHERE carrid IN so_car
      AND fldate IN so_fdt.

* DB Table에서 읽은 데이터 반복 처리
  LOOP AT gt_data INTO gs_data.
*   gs_data에 할당된 데이터를 gs_output에 할당.
    gs_output-carrid = gs_data-carrid.
    gs_output-connid = gs_data-connid.

    IF gs_data-smoker = 'X'.
      gs_output-smoker_cnt = 1.
    ELSE.
      gs_output-nonsmk_cnt = 1.
    ENDIF.

*   COLLECT : Internal Table에 데이터 할당 시 Key Component를 기준으로 데이터 누적
*   Key Component는 Non Numeric Data Type으로 된 Component
    COLLECT gs_output INTO gt_output.
    CLEAR : gs_data, gs_output.
  ENDLOOP.

  SORT gt_output BY carrid connid.

  cl_demo_output=>display( gt_output ).
