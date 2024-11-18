include: "/looker/views/dbt_finance/base/rpt_open_invoice_reconciliation.view.lkml"

view: +rpt_open_invoice_reconciliation {


##################
#---VIEW ADMIN---#
##################

## Owner: Janmot Antonin
## Created date:11/11/24;;
## Updated date:11/11/24;;


##################
#---PARAMETERS---#
##################

#{

  parameter: date_reference_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the date which serves as a reference to compare before and after."
  }

  parameter: open_invoice_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the date at which the invoice was open."
  }

  parameter: min_issued_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum platform issued date to include."
  }

  parameter: max_issued_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the maximum platform issued date to include."
  }

  parameter: min_paid_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum platform paid date to include."
  }

  parameter: max_paid_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the maximum platform paid date to include."
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      platform_invoice_id,
      ns_invoice_id,
      ns_journal_entry,
      ns_je_link,
      admin_dash_link,
      match_case_description,
      is_invoice_open_eoy_2023,
      is_invoice_paid_date_match,
      is_invoice_issued_date_match,
      is_ns_invoice_missing,
      is_lc_amount_approximate_match,
      is_usd_amount_approximate_match,
      platform_invoice_amount_lc,
      platform_invoice_amount_usd,
      ns_invoice_amount_lc,
      ns_invoice_amount_usd,
      platform_netsuite_diff_lc,
      platform_netsuite_diff_usd,
      platform_invoice_paid_date,
      ns_transaction_date,
      platform_invoice_issued_date,
      platform_invoice_paid_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: open_invoice_at_date_reference_description {
    type: string
    description: "Different cases of open invoices to audit. Considering invoices issued before the Date Reference Parameter."
    sql: case
          when ${invoice_status} = 'pending'
                and ${platform_invoice_issued_date} < {% parameter date_reference_parameter %}
          then 'case 1: child pending'
          when ${invoice_status} = 'paid'
                and ${parent_invoice_status} = 'unpaid'
                and ${deel_organization_type} = 'deel_external'
                and  ${platform_invoice_issued_date} < {% parameter date_reference_parameter %}
          then 'case 2: child paid & parent unpaid - deel_external'
          when ${invoice_status} = 'paid'
                and ${deel_organization_type} = 'deel_external'
                and ${platform_invoice_issued_date} < {% parameter date_reference_parameter %}
                and ${platform_parent_invoice_transaction_created_date} >= {% parameter date_reference_parameter %}
          then 'case 3: child issued before date & parent paid after date - deel_external'
        else null end
        ;;
  }

  dimension: is_open_platform_invoice_at_date_parameter  {
    type: yesno
    sql: (coalesce({% parameter open_invoice_date_parameter %} > ${platform_invoice_issued_date}, false) and
      coalesce({% parameter open_invoice_date_parameter %} <= ${platform_invoice_paid_date}, false)) ;;
    description: "Is the platform invoice open at the Open Invoice Date Parameter."
  }

  dimension: is_platform_issued_invoice_within_min_and_max_parameter  {
    type: yesno
    sql: (coalesce({% parameter min_issued_date_parameter %} <= ${platform_invoice_issued_date}, true) and
      coalesce({% parameter max_issued_date_parameter %} >= ${platform_invoice_issued_date}, true)) ;;
    description: "Is the plaftorm invoice issued within the Min/Max Parameter."
  }

  dimension: is_platform_paid_invoice_within_min_and_max_parameter  {
    type: yesno
    sql: (coalesce({% parameter min_paid_date_parameter %} <= ${platform_invoice_paid_date}, true) and
      coalesce({% parameter max_paid_date_parameter %} >= ${platform_invoice_paid_date}, true)) ;;
    description: "Is the platform invoice paid within the Min/Max Parameter."
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_platform_invoice {
    type: count_distinct
    sql: ${platform_invoice_id} ;;
    value_format_name: decimal_0
    description: "Count of invoice from platform."
    drill_fields: [detail*]
  }

  measure: count_ns_invoice {
    type: count_distinct
    sql: ${ns_invoice_id} ;;
    value_format_name: decimal_0
    description: "Count of invoice from ns."
    drill_fields: [detail*]
  }

  measure: total_platform_invoice_lc {
    type: sum
    sql: ${platform_invoice_amount_lc} ;;
    value_format_name: decimal_0
    description: "Total LC of invoice from platform."
    drill_fields: [detail*]
  }

  measure: total_platform_invoice_usd {
    type: sum
    sql: ${platform_invoice_amount_usd} ;;
    value_format_name: currency_value_format
    description: "Total USD of invoice from platform."
    drill_fields: [detail*]
  }

  measure: total_ns_invoice_lc {
    type: sum
    sql: ${ns_invoice_amount_lc} ;;
    value_format_name: decimal_0
    description: "Total LC of invoice from ns."
    drill_fields: [detail*]
  }

  measure: total_ns_invoice_usd {
    type: sum
    sql: ${ns_invoice_amount_usd} ;;
    value_format_name: currency_value_format
    description: "Total USD of invoice from ns."
    drill_fields: [detail*]
  }

  measure: total_abs_platform_invoice_lc {
    type: sum
    sql: ${platform_invoice_abs_amount_lc} ;;
    value_format_name: decimal_0
    description: "Total absolute LC of invoice from platform."
    drill_fields: [detail*]
  }

  measure: total_abs_platform_invoice_usd {
    type: sum
    sql: ${platform_invoice_abs_amount_usd} ;;
    value_format_name: currency_value_format
    description: "Total absolute USD of invoice from platform."
    drill_fields: [detail*]
  }

  measure: total_abs_ns_invoice_lc {
    type: sum
    sql: ${ns_invoice_abs_amount_lc} ;;
    value_format_name: decimal_0
    description: "Total absolute LC of invoice from ns."
    drill_fields: [detail*]
  }

  measure: total_abs_ns_invoice_usd {
    type: sum
    sql: ${ns_invoice_abs_amount_usd} ;;
    value_format_name: currency_value_format
    description: "Total absolute USD of invoice from ns."
    drill_fields: [detail*]
  }

  measure: total_platform_ns_diff_lc {
    type: sum
    sql: ${platform_netsuite_diff_lc} ;;
    value_format_name: decimal_0
    description: "Total LC difference between platform and ns."
    drill_fields: [detail*]
  }

  measure: total_platform_ns_diff_usd {
    type: sum
    sql: ${platform_netsuite_diff_usd} ;;
    value_format_name: currency_value_format
    description: "Total USD difference between platform and ns."
    drill_fields: [detail*]
  }

  measure: total_platform_ns_abs_diff_lc {
    type: sum
    sql: ${platform_netsuite_abs_diff_lc} ;;
    value_format_name: decimal_0
    description: "Total absolute LC difference between platform and ns."
    drill_fields: [detail*]
  }

  measure: total_platform_ns_abs_diff_usd {
    type: sum
    sql: ${platform_netsuite_abs_diff_usd} ;;
    value_format_name: currency_value_format
    description: "Total absolute USD difference between platform and ns."
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
