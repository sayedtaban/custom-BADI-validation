*&---------------------------------------------------------------------*
*& Report  ZTEST_COST_CENTER_VALIDATION
*&---------------------------------------------------------------------*
*& Test Program for Cost Center Validation
*& Purpose: Test the cost center validation functionality
*&---------------------------------------------------------------------*

REPORT ztest_cost_center_validation.

DATA: lv_cost_center TYPE kostl,
      lv_material TYPE matnr,
      lv_plant TYPE werks_d,
      lv_valid TYPE abap_bool,
      lv_message TYPE string,
      lt_allowed_cc TYPE zcl_mm_cost_center_validation=>tt_cost_center_range,
      ls_cc TYPE zcl_mm_cost_center_validation=>ty_cost_center_range.

PARAMETERS: p_matnr TYPE matnr OBLIGATORY,
            p_plant TYPE werks_d,
            p_kostl TYPE kostl OBLIGATORY.

START-OF-SELECTION.

  WRITE: / 'Cost Center Validation Test',
         / '==========================',
         /.

  " Test 1: Validate specific cost center
  WRITE: / 'Test 1: Validate Cost Center',
         / '-----------------------------',
         /.

  TRY.
      zcl_mm_cost_center_validation=>validate_cost_center(
        EXPORTING
          iv_cost_center = p_kostl
          iv_material    = p_matnr
          iv_plant       = p_plant
        IMPORTING
          ev_is_valid    = lv_valid
          ev_error_message = lv_message
      ).

      IF lv_valid = abap_true.
        WRITE: / 'Result: VALID',
               / |Cost Center { p_kostl } is allowed for material { p_matnr }|.
      ELSE.
        WRITE: / 'Result: INVALID',
               / lv_message.
      ENDIF.

    CATCH zcx_mm_validation_error INTO DATA(lx_error).
      WRITE: / 'Error occurred:',
             / lx_error->msgv1.
  ENDTRY.

  SKIP 2.

  " Test 2: Get all allowed cost centers
  WRITE: / 'Test 2: Get Allowed Cost Centers',
         / '----------------------------------',
         /.

  TRY.
      zcl_mm_cost_center_validation=>get_allowed_cost_centers(
        EXPORTING
          iv_material     = p_matnr
          iv_plant        = p_plant
        IMPORTING
          et_cost_centers = lt_allowed_cc
      ).

      WRITE: / |Found { lines( lt_allowed_cc ) } allowed cost center(s):|,
             /.

      LOOP AT lt_allowed_cc INTO ls_cc.
        WRITE: / |  - { ls_cc-kostl }|.
      ENDLOOP.

      IF lines( lt_allowed_cc ) = 0.
        WRITE: / 'No cost centers found in AUSP for this material/plant'.
      ENDIF.

    CATCH zcx_mm_validation_error INTO lx_error.
      WRITE: / 'Error occurred:',
             / lx_error->get_text( ).
  ENDTRY.

  SKIP 2.

  " Test 3: Leading zero handling
  WRITE: / 'Test 3: Leading Zero Handling',
         / '------------------------------',
         /.

  DATA: lv_cc1 TYPE kostl VALUE '0001234567',
        lv_cc2 TYPE kostl VALUE '1234567',
        lv_norm1 TYPE kostl,
        lv_norm2 TYPE kostl.

  " Note: This would need to be exposed as public method or tested differently
  " For demonstration, showing the concept
  WRITE: / 'Original values:',
         / |  CC1: { lv_cc1 }|,
         / |  CC2: { lv_cc2 }|,
         /.

  SKIP 1.
  WRITE: / 'Note: Normalization is handled internally during validation'.

