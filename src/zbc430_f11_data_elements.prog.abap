*&---------------------------------------------------------------------*
*& Report  SAPBC430S_DATA_ELEMENTS                                     *
*&                                                                     *
*&---------------------------------------------------------------------*
*&                                                                     *
*&                                                                     *
*&---------------------------------------------------------------------*

REPORT  zbc430_f11_data_elements.

*Replace ## by Your group- or screennumber and
*uncomment the ABAP-coding

DATA:       result   TYPE zassetsf11.

PARAMETERS: pa_fname TYPE zfirstnamef11,
            pa_lname TYPE zlastnamef11,
            pa_activ TYPE zassetsf11,
            pa_liabs TYPE zliabilitiesf11.

START-OF-SELECTION.

  NEW-LINE.
  WRITE: 'Client:', pa_fname, pa_lname.

  result = pa_activ - pa_liabs.

  NEW-LINE.
  WRITE: 'Finance:', '|', pa_activ, '|', pa_liabs, '|', result, '|'.
