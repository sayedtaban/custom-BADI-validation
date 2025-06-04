*&---------------------------------------------------------------------*
*& Class: AUSP Table Reader Helper
*& Purpose: Helper class for reading characteristic values from AUSP
*&          with proper handling of leading zeros and material/plant combinations
*&---------------------------------------------------------------------*

CLASS zcl_mm_ausp_reader DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_characteristic_value,
        objek TYPE cuobj,
        atinn TYPE atinn,
        atwrt TYPE atwrt,
        atflv TYPE atflv,
      END OF ty_characteristic_value,
      tt_characteristic_value TYPE STANDARD TABLE OF ty_characteristic_value.

    CLASS-METHODS:
      " Read characteristic values from AUSP
      read_characteristic_values
        IMPORTING
          iv_atinn           TYPE atinn
          iv_objek           TYPE cuobj OPTIONAL
          iv_klart           TYPE klassenart DEFAULT '001'
        EXPORTING
          et_values          TYPE tt_characteristic_value
        RAISING
          zcx_mm_validation_error,

      " Build object key from material and plant
      build_object_key
        IMPORTING
          iv_material        TYPE matnr
          iv_plant           TYPE werks_d OPTIONAL
        RETURNING
          VALUE(rv_objek)    TYPE cuobj,

      " Get ATINN from characteristic name
      get_atinn_from_atnam
        IMPORTING
          iv_atnam           TYPE atnam
        RETURNING
          VALUE(rv_atinn)    TYPE atinn
        RAISING
          zcx_mm_validation_error.

  PRIVATE SECTION.
    CLASS-METHODS:
      " Validate object key format
      validate_object_key
        IMPORTING
          iv_objek           TYPE cuobj
        RAISING
          zcx_mm_validation_error.

ENDCLASS.

CLASS zcl_mm_ausp_reader IMPLEMENTATION.

  METHOD read_characteristic_values.
    DATA: lt_ausp TYPE STANDARD TABLE OF ausp,
          ls_ausp TYPE ausp,
          ls_value TYPE ty_characteristic_value.

    CLEAR: et_values.

    " Validate object key if provided
    IF iv_objek IS NOT INITIAL.
      validate_object_key( iv_objek ).
    ENDIF.

    " Read from AUSP table
    IF iv_objek IS NOT INITIAL.
      SELECT objek atinn atwrt atflv
        FROM ausp
        INTO TABLE lt_ausp
        WHERE objek = iv_objek
          AND atinn = iv_atinn
          AND klart = iv_klart.
    ELSE.
      " Read all entries for the characteristic
      SELECT objek atinn atwrt atflv
        FROM ausp
        INTO TABLE lt_ausp
        WHERE atinn = iv_atinn
          AND klart = iv_klart.
    ENDIF.

    " Convert to output format
    LOOP AT lt_ausp INTO ls_ausp.
      CLEAR ls_value.
      ls_value-objek = ls_ausp-objek.
      ls_value-atinn = ls_ausp-atinn.
      ls_value-atwrt = ls_ausp-atwrt.
      ls_value-atflv = ls_ausp-atflv.
      APPEND ls_value TO et_values.
    ENDLOOP.

    " If object key provided but no results found
    IF iv_objek IS NOT INITIAL AND lines( et_values ) = 0.
      RAISE EXCEPTION TYPE zcx_mm_validation_error
        EXPORTING
          textid = zcx_mm_validation_error=>no_cost_centers_found
          msgv1  = iv_objek.
    ENDIF.

  ENDMETHOD.

  METHOD build_object_key.
    " Build object key: Material + Plant (if provided)
    " Format: Material (18 chars) + Plant (4 chars) = 22 chars
    IF iv_plant IS NOT INITIAL.
      CONCATENATE iv_material iv_plant INTO rv_objek.
    ELSE.
      rv_objek = iv_material.
    ENDIF.

    " Ensure proper length (pad if needed)
    IF strlen( rv_objek ) < 22.
      rv_objek = |{ rv_objek WIDTH = 22 }|.
    ENDIF.

  ENDMETHOD.

  METHOD get_atinn_from_atnam.
    " Read ATINN from CABN table
    SELECT SINGLE atinn
      FROM cabn
      INTO rv_atinn
      WHERE atnam = iv_atnam.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_mm_validation_error
        EXPORTING
          textid = zcx_mm_validation_error=>characteristic_not_found
          msgv1  = iv_atnam.
    ENDIF.

  ENDMETHOD.

  METHOD validate_object_key.
    " Validate object key format
    " Should be 18 chars (material) or 22 chars (material + plant)
    DATA: lv_length TYPE i.

    lv_length = strlen( iv_objek ).

    IF lv_length < 18 OR lv_length > 22.
      RAISE EXCEPTION TYPE zcx_mm_validation_error
        EXPORTING
          textid = zcx_mm_validation_error=>invalid_cost_center
          msgv1  = iv_objek.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

