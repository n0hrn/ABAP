*&---------------------------------------------------------------------*
*& Include          MZSCREEN_F11_O01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module TRANS_TO_SCREEN OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE trans_to_screen OUTPUT.
  MOVE-CORRESPONDING wa_spfli TO sdyn_conn.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module MODIFY_SCREEN OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE modify_screen OUTPUT.
  IF gv_gubun = 1.
    LOOP AT SCREEN.
      IF screen-group1 = 'AMD'.
        screen-input = gv_gubun.
      ENDIF.

      IF screen-name = 'SDYN_CONN-CITYTO'.
        screen-intensified = 1.
      ENDIF.

      IF screen-name = 'SDYN_CONN-AIRPFROM'.
        screen-active = 0.
      ENDIF.

*      IF screen-name = 'SDYN_CONN-CARRID'.
*        screen-values_in_combo = 1.
*      ENDIF.

      MODIFY SCREEN.

    ENDLOOP.
  ENDIF.
ENDMODULE.
