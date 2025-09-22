*&---------------------------------------------------------------------*
*& Class: BADI Implementation for Cost Center Validation
*& Purpose: BADI implementation for PR/PO cost center validation
*&          Works for both interactive and BAPI scenarios
*&---------------------------------------------------------------------*

CLASS zcl_mm_badi_cost_center_validation DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES:
      if_ex_purchase_requisition,
      if_ex_purchase_order.

    METHODS:
      constructor.

  PRIVATE SECTION.
    METHODS:
      validate_pr_po_cost_center
        IMPORTING
          is_header TYPE any
          it_items  TYPE STANDARD TABLE OPTIONAL
        EXPORTING
          ev_valid  TYPE abap_bool
          ev_message TYPE string
        RAISING
          zcx_mm_validation_error.

ENDCLASS.

CLASS zcl_mm_badi_cost_center_validation IMPLEMENTATION.

  METHOD constructor.
    " Initialize BADI implementation
  ENDMETHOD.

  " BADI Method: Purchase Requisition - Before Save
  METHOD if_ex_purchase_requisition~before_save.
    DATA: lv_valid TYPE abap_bool,
          lv_message TYPE string,
          ls_item TYPE eban,
          lv_material TYPE matnr,
          lv_plant TYPE werks_d,
          lv_cost_center TYPE kostl.

    " Loop through PR items
    LOOP AT im_eban INTO ls_item.
      " Get cost center from PR item
      lv_cost_center = ls_item-kostl.
      lv_material = ls_item-matnr.
      lv_plant = ls_item-werks.

      " Skip if no cost center
      IF lv_cost_center IS INITIAL.
        CONTINUE.
      ENDIF.

      " Validate cost center
      TRY.
          zcl_mm_cost_center_validation=>validate_cost_center(
            EXPORTING
              iv_cost_center = lv_cost_center
              iv_material    = lv_material
              iv_plant       = lv_plant
            IMPORTING
              ev_is_valid    = lv_valid
              ev_error_message = lv_message
          ).

          IF lv_valid = abap_false.
            " Set error message
            MESSAGE e001(zmm_cc_validation) WITH lv_cost_center lv_message.
            " This will prevent PR save
          ENDIF.

        CATCH zcx_mm_validation_error INTO DATA(lx_error).
          MESSAGE e002(zmm_cc_validation) WITH lx_error->msgv1.
      ENDTRY.

    ENDLOOP.

  ENDMETHOD.

  " BADI Method: Purchase Requisition - After Save
  METHOD if_ex_purchase_requisition~after_save.
    " Additional processing after save if needed
  ENDMETHOD.

  " BADI Method: Purchase Order - Before Save
  METHOD if_ex_purchase_order~before_save.
    DATA: lv_valid TYPE abap_bool,
          lv_message TYPE string,
          ls_item TYPE ekpo,
          lv_material TYPE matnr,
          lv_plant TYPE werks_d,
          lv_cost_center TYPE kostl.

    " Loop through PO items
    LOOP AT im_ekpo INTO ls_item.
      " Get cost center from PO item
      lv_cost_center = ls_item-kostl.
      lv_material = ls_item-matnr.
      lv_plant = ls_item-werks.

      " Skip if no cost center
      IF lv_cost_center IS INITIAL.
        CONTINUE.
      ENDIF.

      " Validate cost center
      TRY.
          zcl_mm_cost_center_validation=>validate_cost_center(
            EXPORTING
              iv_cost_center = lv_cost_center
              iv_material    = lv_material
              iv_plant       = lv_plant
            IMPORTING
              ev_is_valid    = lv_valid
              ev_error_message = lv_message
          ).

          IF lv_valid = abap_false.
            " Set error message
            MESSAGE e001(zmm_cc_validation) WITH lv_cost_center lv_message.
            " This will prevent PO save
          ENDIF.

        CATCH zcx_mm_validation_error INTO DATA(lx_error).
          MESSAGE e002(zmm_cc_validation) WITH lx_error->msgv1.
      ENDTRY.

    ENDLOOP.

  ENDMETHOD.

  " BADI Method: Purchase Order - After Save
  METHOD if_ex_purchase_order~after_save.
    " Additional processing after save if needed
  ENDMETHOD.

  METHOD validate_pr_po_cost_center.
    " Common validation logic (if needed)
  ENDMETHOD.

ENDCLASS.


