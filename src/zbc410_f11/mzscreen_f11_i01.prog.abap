*&---------------------------------------------------------------------*
*& Include          MZSCREEN_F11_I01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0100 INPUT.
  CASE command.
    WHEN 'X'.
      LEAVE TO SCREEN 0.
  ENDCASE.

  CASE ok_code.
    WHEN 'CHG'.
      IF gv_gubun = 0.
        gv_gubun = 1.
      ELSE.
        CLEAR gv_gubun.
      ENDIF.
  ENDCASE.
ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  GET_DATA_CONNECTION  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE get_data_connection INPUT.
  SELECT SINGLE *
    INTO wa_spfli
    FROM spfli
    WHERE carrid = sdyn_conn-carrid
      AND connid = sdyn_conn-connid.

  IF sy-subrc <> 0.
    CLEAR wa_spfli.
  ENDIF.

ENDMODULE.
