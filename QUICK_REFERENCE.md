# Quick Reference Guide - Cost Center Validation

## Key Classes and Methods

### ZCL_MM_COST_CENTER_VALIDATION

**Main Validation Method:**
```abap
zcl_mm_cost_center_validation=>validate_cost_center(
  EXPORTING
    iv_cost_center = '0001234567'
    iv_material    = 'MATERIAL001'
    iv_plant       = '1000'
  IMPORTING
    ev_is_valid    = lv_valid
    ev_error_message = lv_message
).
```

**Get Allowed Cost Centers:**
```abap
zcl_mm_cost_center_validation=>get_allowed_cost_centers(
  EXPORTING
    iv_material     = 'MATERIAL001'
    iv_plant        = '1000'
  IMPORTING
    et_cost_centers = lt_allowed_cc
).
```

### ZCL_MM_BADI_COST_CENTER_VALIDATION

**BADI Methods:**
- `IF_EX_PURCHASE_REQUISITION~BEFORE_SAVE` - PR validation
- `IF_EX_PURCHASE_ORDER~BEFORE_SAVE` - PO validation

### BAPI Function Modules

**PR Validation:**
```abap
CALL FUNCTION 'ZBAPI_PR_VALIDATION'
  EXPORTING
    it_pr_items = lt_items
  IMPORTING
    ev_success  = lv_success
    et_return   = lt_return.
```

**PO Validation:**
```abap
CALL FUNCTION 'ZBAPI_PO_VALIDATION'
  EXPORTING
    it_po_items = lt_items
  IMPORTING
    ev_success  = lv_success
    et_return   = lt_return.
```

## Configuration Checklist

- [ ] Create characteristic `Z_COST_CENTER` in CL02
- [ ] Assign characteristic to material class
- [ ] Maintain cost center values in characteristics
- [ ] Create message class `ZMM_CC_VALIDATION` in SE91
- [ ] Activate BADI for PR in SE19
- [ ] Activate BADI for PO in SE19
- [ ] Test with sample PR/PO

## Common Issues

| Issue | Solution |
|-------|----------|
| Characteristic not found | Check characteristic name in CL02 |
| No cost centers found | Verify material has characteristic assigned |
| Leading zeros issue | Normalization handled automatically |
| BADI not triggered | Verify activation in SE19 |

## Transaction Codes

- **CL02**: Characteristic Maintenance
- **CL01**: Class Maintenance
- **SE19**: BADI Implementation
- **SE91**: Message Class
- **MM01**: Material Master
- **ME51N**: Create PR
- **ME21N**: Create PO

## Characteristic Name

Default: `Z_COST_CENTER`  
Location: `ZCL_MM_COST_CENTER_VALIDATION->GET_CHARACTERISTIC_ATINN`

## Message Class

Name: `ZMM_CC_VALIDATION`  
Messages:
- 001: Cost Center &1 is not allowed for material &2
- 002: Validation error: &1
- 003: Characteristic &1 not found in system

