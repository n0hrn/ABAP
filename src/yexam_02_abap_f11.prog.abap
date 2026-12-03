*&---------------------------------------------------------------------*
*& Report YEXAM_02_ABAP_F11
*&---------------------------------------------------------------------*
*&*&*& Program     : YEXAM_02_ABAP_F11
*& Title       : ABAP 시험 강사님 코드
*&---------------------------------------------------------------------*
*& Description : ABAP 시험_강사님 코드_1 / Level 6 Report Program 1
*&---------------------------------------------------------------------*
*& Author      : 노현민
*& Created     : 2026.12.02
*&---------------------------------------------------------------------*
REPORT yexam_02_abap_f11 MESSAGE-ID zmessage_f11.
*&---------------------------------------------------------------------*
*& 1. 타입 / 데이터 선언
*&---------------------------------------------------------------------*
* Output Data Variable
DATA : gt_output TYPE TABLE OF ycust_mileage_f11,
       gs_output LIKE LINE OF gt_output.

* Get DB Table data Variable
DATA : BEGIN OF gs_data,
         id       TYPE scustom-id,
         name     TYPE scustom-name,
         fldate   TYPE sbook-fldate,
         distance TYPE spfli-distance,
         distid   TYPE spfli-distid,
       END OF gs_data, gt_data LIKE TABLE OF gs_data.

DATA : gv_name TYPE string.

DATA : gs_quarter TYPE p99sg_quarter.

* Selection Screen
SELECT-OPTIONS : so_id  FOR gs_output-id,
                 so_fdt FOR gs_data-fldate NO-EXTENSION.
PARAMETERS pa_name TYPE scustom-name.

INITIALIZATION.
  so_fdt-sign   = 'I'.
  so_fdt-option = 'BT'.
  so_fdt-low(4) = sy-datum(4) - 1.
  so_fdt-low    = so_fdt-low(4) && '0101'.
  so_fdt-high   = sy-datum.
  APPEND so_fdt.

AT SELECTION-SCREEN.
  READ TABLE so_fdt INDEX 1.
  IF so_fdt IS INITIAL.
    MESSAGE e009.
  ENDIF.

  IF pa_name IS NOT INITIAL AND strlen( pa_name ) < 3.
    MESSAGE e010.
  ENDIF.

START-OF-SELECTION.
  gv_name = '%' && pa_name && '%'.

* Read Data DB Table
  SELECT a~id a~name b~fldate c~distance c~distid
  INTO CORRESPONDING FIELDS OF TABLE gt_data
  FROM scustom AS a
  JOIN sbook   AS b ON a~id = b~customid
  JOIN spfli   AS c ON b~carrid = c~carrid AND b~connid = c~connid
  WHERE a~id IN so_id
  AND b~fldate IN so_fdt
  AND a~name LIKE gv_name
  AND b~cancelled <> 'X'.

  LOOP AT gt_data INTO gs_data.
    MOVE-CORRESPONDING gs_data TO gs_output.
    gs_output-mileage = gs_data-distance.

    IF gs_data-distid = 'KM'.
      CALL FUNCTION 'UNIT_CONVERSION_SIMPLE'
        EXPORTING
          input                = gs_data-distance
          unit_in              = gs_data-distid
          unit_out             = 'MI'
        IMPORTING
          output               = gs_output-mileage
        EXCEPTIONS
          conversion_not_found = 1
          division_by_zero     = 2
          input_invalid        = 3
          output_invalid       = 4
          overflow             = 5
          type_invalid         = 6
          units_missing        = 7
          unit_in_not_found    = 8
          unit_out_not_found   = 9
          OTHERS               = 10.
      IF sy-subrc <> 0.
* Implement suitable error handling here
      ENDIF.
      gs_output-distid = 'MI'.
    ENDIF.

    CALL FUNCTION 'HR_99S_GET_QUARTER'
      EXPORTING
        im_date    = gs_data-fldate
      IMPORTING
        ex_quarter = gs_quarter.

    CASE gs_quarter-q.
      WHEN '01'.
        gs_output-quater1 = gs_output-mileage.
      WHEN '02'.
        gs_output-quater2 = gs_output-mileage.
      WHEN '03'.
        gs_output-quater3 = gs_output-mileage.
      WHEN '04'.
        gs_output-quater4 = gs_output-mileage.
    ENDCASE.

    gs_output-book_cnt = 1.
    COLLECT gs_output INTO gt_output.
    CLEAR : gs_data, gs_output, gs_quarter.
  ENDLOOP.

  LOOP AT gt_output INTO gs_output.
    IF gs_output-mileage >= 100000 OR gs_output-book_cnt >= 50.
      gs_output-grade = 'D'.
      gs_output-grade_txt = 'Diamond'.
    ELSEIF gs_output-mileage >= 50000 OR gs_output-book_cnt >= 30.
      gs_output-grade = 'P'.
      gs_output-grade_txt = 'Platinum'.
    ELSEIF gs_output-mileage >= 30000 OR gs_output-book_cnt >= 20.
      gs_output-grade = 'G'.
      gs_output-grade_txt = 'GOLD'.
    ELSE.
      gs_output-grade = 'S'.
      gs_output-grade_txt = 'Silver'.
    ENDIF.
    MODIFY gt_output FROM gs_output TRANSPORTING grade grade_txt.
  ENDLOOP.

  SORT gt_output BY id.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(go_salv)
                              CHANGING  t_table      = gt_output ).

      go_salv->get_columns( )->set_optimize( 'X' ).

      go_salv->display( ).
    CATCH cx_salv_msg.
      MESSAGE 'ALV 생성 오류' TYPE 'I'.
  ENDTRY.
