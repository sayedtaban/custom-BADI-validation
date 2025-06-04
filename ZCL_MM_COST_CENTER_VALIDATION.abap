*&---------------------------------------------------------------------*
*& Report  ZCL_MM_COST_CENTER_VALIDATION
*&---------------------------------------------------------------------*
*& Class: Cost Center Validation based on AUSP Characteristics
*& Purpose: Validates cost centers from AUSP table characteristics
*&          during PR/PO processing (interactive and BAPI)
*&---------------------------------------------------------------------*

CLASS zcl_mm_cost_center_validation DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_cost_center_range,
        kostl TYPE kostl,
        valid TYPE abap_bool,
      END OF ty_cost_center_range,
      tt_cost_center_range TYPE STANDARD TABLE OF ty_cost_center_range.

    CLASS-METHODS:
      " Main validation method for PR/PO
      validate_cost_center
        IMPORTING
          iv_cost_center      TYPE kostl
          iv_material         TYPE matnr OPTIONAL
          iv_plant            TYPE werks_d OPTIONAL
        EXPORTING
          ev_is_valid         TYPE abap_bool
          ev_error_message    TYPE string
        RAISING
          zcx_mm_validation_error,

      " Get allowed cost centers from characteristics
      get_allowed_cost_centers
        IMPORTING
          iv_material         TYPE matnr OPTIONAL
          iv_plant            TYPE werks_d OPTIONAL
        EXPORTING
          et_cost_centers     TYPE tt_cost_center_range
        RAISING
          zcx_mm_validation_error.

  PRIVATE SECTION.
    CLASS-DATA:
      " Cache for characteristic internal number
      gv_atinn_cost_center TYPE atinn,
      " Cache for allowed cost centers
      gt_allowed_cost_centers TYPE tt_cost_center_range.

    CLASS-METHODS:
      " Get characteristic internal number (ATINN)
      get_characteristic_atinn
        RETURNING
          VALUE(rv_atinn) TYPE atinn
        RAISING
          zcx_mm_validation_error,

      " Read cost centers from AUSP table
      read_cost_centers_from_ausp
        IMPORTING
          iv_atinn           TYPE atinn
          iv_material        TYPE matnr OPTIONAL
          iv_plant           TYPE werks_d OPTIONAL
        EXPORTING
          et_cost_centers    TYPE tt_cost_center_range
        RAISING
          zcx_mm_validation_error,

      " Normalize cost center (handle leading zeros)
      normalize_cost_center
        IMPORTING
          iv_cost_center     TYPE any
        RETURNING
          VALUE(rv_normalized) TYPE kostl.

ENDCLASS.

CLASS zcl_mm_cost_center_validation IMPLEMENTATION.

  METHOD validate_cost_center.
    DATA: lt_allowed_cc TYPE tt_cost_center_range,
          lv_normalized_cc TYPE kostl,
          lv_found TYPE abap_bool.

    CLEAR: ev_is_valid, ev_error_message.

    " Normalize input cost center (handle leading zeros)
    lv_normalized_cc = normalize_cost_center( iv_cost_center ).

    " Get allowed cost centers from AUSP
    get_allowed_cost_centers(
      EXPORTING
        iv_material = iv_material
        iv_plant    = iv_plant
      IMPORTING
        et_cost_centers = lt_allowed_cc
    ).

    " Check if cost center is in allowed list
    READ TABLE lt_allowed_cc
      WITH KEY kostl = lv_normalized_cc
      TRANSPORTING NO FIELDS.

    IF sy-subrc = 0.
      ev_is_valid = abap_true.
    ELSE.
      ev_is_valid = abap_false.
      ev_error_message = |Cost Center { lv_normalized_cc } is not allowed for this material/plant combination|.
    ENDIF.

  ENDMETHOD.

  METHOD get_allowed_cost_centers.
    DATA: lv_atinn TYPE atinn.

    CLEAR: et_cost_centers.

    " Get characteristic internal number
    lv_atinn = get_characteristic_atinn( ).

    " Read from AUSP table
    read_cost_centers_from_ausp(
      EXPORTING
        iv_atinn        = lv_atinn
        iv_material     = iv_material
        iv_plant        = iv_plant
      IMPORTING
        et_cost_centers = et_cost_centers
    ).

  ENDMETHOD.

  METHOD get_characteristic_atinn.
    DATA: lv_atnam TYPE atnam VALUE 'Z_COST_CENTER', " Configure characteristic name
          ls_cabn TYPE cabn.

    " Use cached value if available
    IF gv_atinn_cost_center IS NOT INITIAL.
      rv_atinn = gv_atinn_cost_center.
      RETURN.
    ENDIF.

    " Read from CABN table
    SELECT SINGLE atinn
      FROM cabn
      INTO rv_atinn
      WHERE atnam = lv_atnam.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_mm_validation_error
        EXPORTING
          textid = zcx_mm_validation_error=>characteristic_not_found
          msgv1  = lv_atnam.
    ENDIF.

    " Cache the value
    gv_atinn_cost_center = rv_atinn.

  ENDMETHOD.

  METHOD read_cost_centers_from_ausp.
    DATA: lt_ausp TYPE STANDARD TABLE OF ausp,
          ls_ausp TYPE ausp,
          lv_objek TYPE cuobj,
          lv_atwrt TYPE atwrt,
          ls_cost_center TYPE ty_cost_center_range,
          lv_normalized_cc TYPE kostl.

    CLEAR: et_cost_centers.

    " Build object key (material + plant if provided)
    IF iv_material IS NOT INITIAL.
      CONCATENATE iv_material iv_plant INTO lv_objek.
    ELSE.
      " If no material, read all characteristics for the ATINN
      lv_objek = space.
    ENDIF.

    " Read from AUSP table
    IF iv_material IS NOT INITIAL.
      " Read for specific material/plant
      SELECT objek atinn atwrt
        FROM ausp
        INTO TABLE lt_ausp
        WHERE objek = lv_objek
          AND atinn = iv_atinn
          AND klart = '001'. " Class type 001 = Material
    ELSE.
      " Read all entries for the characteristic
      SELECT objek atinn atwrt
        FROM ausp
        INTO TABLE lt_ausp
        WHERE atinn = iv_atinn
          AND klart = '001'.
    ENDIF.

    " Process results and normalize cost centers
    LOOP AT lt_ausp INTO ls_ausp.
      lv_atwrt = ls_ausp-atwrt.
      
      " Normalize cost center (handle leading zeros)
      lv_normalized_cc = normalize_cost_center( lv_atwrt ).

      " Check if already in list
      READ TABLE et_cost_centers
        WITH KEY kostl = lv_normalized_cc
        TRANSPORTING NO FIELDS.

      IF sy-subrc <> 0 AND lv_normalized_cc IS NOT INITIAL.
        ls_cost_center-kostl = lv_normalized_cc.
        ls_cost_center-valid = abap_true.
        APPEND ls_cost_center TO et_cost_centers.
      ENDIF.
    ENDLOOP.

    " If no material specified and no results, raise error
    IF lines( et_cost_centers ) = 0 AND iv_material IS NOT INITIAL.
      RAISE EXCEPTION TYPE zcx_mm_validation_error
        EXPORTING
          textid = zcx_mm_validation_error=>no_cost_centers_found
          msgv1  = iv_material.
    ENDIF.

  ENDMETHOD.

  METHOD normalize_cost_center.
    DATA: lv_char_value TYPE string,
          lv_numeric_part TYPE string,
          lv_length TYPE i.

    " Convert to string
    lv_char_value = iv_cost_center.

    " Remove leading/trailing spaces
    CONDENSE lv_char_value.

    " Check if it's numeric
    TRY.
        " Try to convert to number to remove leading zeros
        DATA(lv_number) = |{ lv_char_value ALPHA = OUT }|.
        
        " Cost centers are typically 10 characters, pad with leading zeros
        lv_length = strlen( lv_number ).
        IF lv_length < 10.
          " Pad with leading zeros to 10 characters
          rv_normalized = |{ lv_number ALPHA = IN }|.
        ELSE.
          rv_normalized = lv_number.
        ENDIF.

        " Ensure it's exactly 10 characters (SAP standard)
        IF strlen( rv_normalized ) > 10.
          rv_normalized = rv_normalized(10).
        ELSEIF strlen( rv_normalized ) < 10.
          " Pad with leading zeros
          rv_normalized = |{ rv_normalized ALPHA = IN WIDTH = 10 }|.
        ENDIF.

      CATCH cx_root.
        " If not numeric, return as is (trimmed)
        rv_normalized = lv_char_value.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

