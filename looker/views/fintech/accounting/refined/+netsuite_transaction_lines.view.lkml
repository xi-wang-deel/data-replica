include: "../base/netsuite_transaction_lines.view.lkml"
view: +netsuite_transaction_lines {


##################
#---VIEW ADMIN---#
##################

## Owner: Janmot Antonin
## Created date:03/01/25;;
## Updated date:03/01/25;;


##################
#---PARAMETERS---#
##################

#{

  parameter: max_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the maximum date to include."
  }

  parameter: min_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum date to include."
  }

  parameter: join_level {
    type: string
    group_label: "Join Level"
    description: "Select the time granularity for the join."
    allowed_value: {
      label: "Yearly"
      value: "yearly"
    }
    allowed_value: {
      label: "Monthly"
      value: "monthly"
    }
    default_value: "yearly"
  }

#}

############
#---SETS---#
############

#{
    set: detail {
      fields: [
          unique_key,
          transaction_id,
          account_number,
          reconciliation_id,
          invoice_id,
          journal_entry_id,
          transaction_line_invoice_id,
          profile_id,
          organization_id,
          internal_org_id,
          entity_id,
          account_name,
          currency,
          subsidiary_currency,
          memo,
          created_by_email,
          account_subsidiary_name,
          transaction_subsidiary_name,
          transaction_entity_name,
          vendor_entity_name,
          amount_lc,
          amount_usd,
          subsidiary_currency_amount,
          fx_rate,
          lc_fx_rate,
          subsidiary_currency_fx_rate,
          external_id,
          external_id_prefix,
          external_id_suffix,
          is_ns_automated_creation,
          transaction_date,
          posting_date,
          reversal_date
      ]
    }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_transaction_lines_in_date_filters {
    type: yesno
    group_label: "Boolean"
    description: "Indicates if the transaction line should be considered depending on the date filters."
    sql: case
          when
            (
              (${posting_date} < coalesce({% parameter max_date_parameter %}, current_date))
                and (${reversal_date} >= coalesce({% parameter max_date_parameter %}, current_date) or ${reversal_date} is null)
                and ${posting_date} >= coalesce({% parameter min_date_parameter %}, '2000-01-01')
            )
          then true
          else false
      end;;
    drill_fields: [detail*]
  }

  dimension: amount_in_date_filters_usd {
    type: number
    group_label: "Amounts"
    description: "Amount in Local Currency in date filter"
    sql: iff(${is_transaction_lines_in_date_filters} = true, ${amount_usd}, null) ;;
    drill_fields: [detail*]
  }

  dimension: amount_in_date_filters_lc {
    type: number
    group_label: "Amounts"
    description: "Amount in USD in date filter"
    sql: iff(${is_transaction_lines_in_date_filters} = true, ${amount_lc}, null) ;;
    drill_fields: [detail*]
  }

  dimension: subsidiary_currency_amount_in_date_filters {
    type: number
    group_label: "Amounts"
    description: "Amount in Subsidiary Currency in date filter"
    sql: iff(${is_transaction_lines_in_date_filters} = true, ${subsidiary_currency_amount}, null) ;;
    drill_fields: [detail*]
  }

  dimension: period_type {
    type: string
    group_label: " Join Level"
    sql: {% parameter join_level %} ;;
    description: "Time granularity for the join with FX table."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_amount_lc {
    type: sum
    sql: ${amount_lc} ;;
    label: "LC Amount"
    value_format_name: decimal_2
    description: "Sum of Amount in Local Currency."
    drill_fields: [detail*]
  }

  measure: total_amount_usd {
    type: sum
    sql: ${amount_usd} ;;
    label: "USD Amount"
    value_format_name: usd
    description: "Sum of Amount in USD"
    drill_fields: [detail*]
  }

  measure: total_subsidiary_currency_amount {
    type: sum
    sql: ${subsidiary_currency_amount} ;;
    label: "Subsidiary Currency Amount"
    value_format_name: decimal_2
    group_label: "Subsidiary Currency Amounts"
    description: "Sum of Amount in Subsidiary Currency"
    drill_fields: [detail*]
  }

  measure: total_amount_usd_reversed {
    type: sum
    sql: ${amount_usd} * -1;;
    label: "USD Amount (*-1)"
    value_format_name: usd
    description: "Sum of Amount in USD * -1"
    drill_fields: [detail*]
  }

  measure: sum_abs_amount_lc {
    type: sum
    sql: abs(${amount_lc}) ;;
    label: "LC Abs Amount"
    value_format_name: decimal_2
    description: "Sum of Abs Amount in Local Currency."
    drill_fields: [detail*]
  }

  measure: total_abs_amount_usd {
    type: sum
    sql: abs(${amount_usd}) ;;
    label: "USD Abs Amount"
    value_format_name: usd
    description: "Sum of Abs Amount in USD"
    drill_fields: [detail*]
  }

  measure: sum_amount_in_date_filters_lc {
    type: sum
    sql: ${amount_in_date_filters_lc} ;;
    label: "LC Amount in date filter"
    value_format_name: decimal_2
    description: "Sum of Amount in Local Currency in date filter"
    drill_fields: [detail*]
  }

  measure: sum_amount_in_date_filters_usd {
    type: sum
    sql: ${amount_in_date_filters_usd} ;;
    label: "USD Amount in date filter"
    value_format_name: usd
    description: "Sum of Amount in USD in date filter"
    drill_fields: [detail*]
  }

  measure: sum_subsidiary_currency_amount_in_date_filters {
    type: sum
    sql: ${subsidiary_currency_amount_in_date_filters} ;;
    label: "Subsidiary Currency Amount in date filter"
    value_format_name: decimal_2
    description: "Sum of Amount in Subsidiary Currency in date filter"
    drill_fields: [detail*]
    group_label: "Subsidiary Currency Amounts"
  }

  measure: usd_to_subsidiary_ratio_in_date_filters {
    type: number
    group_label: "FX Ratios"
    label: "USD to Subsidiary Ratio (Date Filters)"
    description: "Ratio of sum USD amount to sum subsidiary currency amount in date filters. Null if denominator is 0 or null."
    sql: round(div0(${sum_amount_in_date_filters_usd}, ${sum_subsidiary_currency_amount_in_date_filters}), 6) ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
