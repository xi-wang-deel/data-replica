# _custom_invoice_fields_interface.view.lkml

view: _custom_invoice_fields_interface {
  # This view acts as a contract, declaring all fields that
  # 'custom_invoice_fields.view.lkml' depends on from an extending view.
  # It does not need a sql_table_name.
  # Concrete views (like dim_payment_statements) will provide the actual
  # SQL definitions for these fields.

  # Fields needed for Dimensions in custom_invoice_fields
  dimension_group: created {
    type: time
    # No sql: here. This will be provided by the concrete view.
    # You can optionally list timeframes if custom_invoice_fields strictly
    # needs specific ones, but often it's better to let the concrete view
    # define its own desired timeframes.
    # If custom_invoice_fields uses created_date, created_week, created_month,
    # created_quarter, and created_raw, those will be available if the
    # concrete view's dimension_group: created provides them.
  }

  dimension_group: paid {
    type: time
  }

  dimension_group: processed {
    type: time
  }

  dimension_group: payment_processed {
    type: time
  }

  dimension_group: issued {
    type: time
  }

  dimension_group: money_received {
    type: time
  }

  dimension_group: due {
    type: time
  }

  dimension_group: updated { # Assuming 'updated_raw' comes from this
    type: time
  }

  dimension: payment_method { type: string }
  dimension: payment_method_type { type: string }

  dimension: organization_payment_terms_id { type: string }
  dimension: is_parent_invoice { type: yesno }
  dimension: automation_rule_id { type: string }
  dimension: autopay_rule_id { type: string } # For measures

  # Fields needed for Measures in custom_invoice_fields
  dimension: contract_id { type: string }
  dimension: status { type: string }
  dimension: invoice_id { type: string } # Often a primary_key in concrete views
  dimension: organization_id { type: string }
  dimension: profile_id { type: string }
  dimension: transaction_id { type: string }

  # Numeric fields - assuming these resolve to numbers for calculations
  # If they are strings in the DB, concrete views might need to CAST
  # or ensure the DB handles implicit conversion.
  dimension: fee { type: number }
  dimension: conversion_rate { type: number }
  dimension: adjustment { type: number }
  dimension: amount { type: number }
  dimension: amount_usd { type: number }
  dimension: payment_amount { type: number }
  dimension: payment_amount_usd { type: number }
  dimension: admin_dash_link { type: string }
  dimension: netx_type { type: string }
  dimension: type { type: string }
  dimension: receivable_status { type: string }


  # --- NOTES on other types of dependencies --- #
  # 1. Direct Table Column References:
  #    Your 'custom_invoice_fields' view uses direct references like:
  #    - ${TABLE}."EARLY_PAYOUT_FEE" in 'early_payout_fee' dimension
  #    - ${TABLE}."PRO_RATA" in 'is_pro_rata' dimension
  #    - ${TABLE}."TOTAL_DEEL_FEES_LOCAL_CURRENCY" in 'sum_total_deel_fees_local_currency' measure
  #    These are NOT declared in this interface because they depend on the physical
  #    table structure of the extending view (e.g., 'dim_payment_statements').
  #    Ensure these columns exist in the tables your concrete views point to.
  #    Alternatively, wrap these table columns in dimensions within your concrete views
  #    and then reference those dimension names from 'custom_invoice_fields',
  #    which would then require them to be declared here in the interface.

  # 2. External LookML Object References:
  #    Your 'days_paid_after_issue_and_review_cutoff' dimension uses:
  #    - ${team.invoicereviewdays}
  #    This refers to a field in another LookML view/object named 'team'.
  #    This interface cannot declare such external dependencies. You must ensure that
  #    'team.invoicereviewdays' is available in the scope of your Explores where
  #    'custom_invoice_fields' (via an extending view) is used, typically by defining
  #    a join to the 'team' view in your Explore.

  # 3. LookML Parameters:
  #    Your view uses '{% parameter timeframe_picker %}' which is a LookML
  #    parameter and correctly not part of this interface.
}
