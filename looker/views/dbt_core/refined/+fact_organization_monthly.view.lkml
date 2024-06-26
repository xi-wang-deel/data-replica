include: "/looker/views/dbt_core/base/fact_organization_monthly.view.lkml"

view: +fact_organization_monthly {

##################
#----CORE MEASURES----#
##################

#{

  measure: count_contracts_active_monthly {
    group_label: "Contract Measures"
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
    type: sum
    sql: ${TABLE}.contracts_active_monthly ;;
    drill_fields: [detail*, count_contracts_active_monthly]
  }

  measure: count_contracts_new_monthly {
    group_label: "Contract Measures"
    description: "Distinct count of new contracts for an organization in a given month. This is across all contract types. New is defined as a contract within the same calendar month as activation."
    type: sum
    sql: ${TABLE}.contracts_new_monthly ;;
    drill_fields: [detail*, count_contracts_new_monthly]
  }

  measure: count_terminations_executed {
    group_label: "Contract Measures"
    description: "Count of terminations executed by an organization in given time period. This is captured across all contacts types."
    type: sum
    sql: ${TABLE}.terminations_executed ;;
    drill_fields: [detail*, count_terminations_executed]
  }

  measure: count_terminations_addressable_executed {
    group_label: "Contract Measures"
    description: "Count of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type."
    type: sum
    sql: ${TABLE}.terminations_addressable_executed ;;
    drill_fields: [detail*, count_terminations_addressable_executed]
  }

  measure: count_engage_plugins_active_monthly {
    group_label: "Product Usage Measures"
    description: "Distinct count of engage plugins with a status = active in a given month"
    type: sum
    sql: ${TABLE}.engage_plugins_active_monthly ;;
    drill_fields: [detail*, count_engage_plugins_active_monthly]
  }

  measure: count_zd_tickets_created {
    group_label: "Engagement Measures"
    description: "Count of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status."
    type: sum
    sql: ${TABLE}.zd_tickets_created ;;
    drill_fields: [detail*, count_engage_plugins_active_monthly]
  }

  measure: count_csat_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of total CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted ;;
    drill_fields: [detail*, count_csat_reviews_submitted]
  }

  measure: count_csat_reviews_submitted_good {
    group_label: "Engagement Measures"
    description: "Count of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_good ;;
    drill_fields: [detail*, count_csat_reviews_submitted_good]
  }

  measure: count_csat_reviews_submitted_bad {
    group_label: "Engagement Measures"
    description: "Count of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_bad ;;
    drill_fields: [detail*, count_csat_reviews_submitted_bad]
  }

  measure: count_csat_reviews_submitted_neutral {
    group_label: "Engagement Measures"
    description: "Count of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_neutral ;;
    drill_fields: [detail*, count_csat_reviews_submitted_neutral]
  }

  measure: count_contracts_payable_monthly {
    group_label: "Contract Measures"
    description: "Distinct count of contracts with paid/issued invoices in a given month paid by the organization"
    type: sum
    sql: ${TABLE}.contracts_payable_monthly ;;
    drill_fields: [detail*, count_contracts_payable_monthly]
  }

  measure: count_invoices_paid {
    group_label: "Payment Measures"
    description: "Count of invoices paid for an organization"
    type: sum
    sql: ${TABLE}.invoices_paid ;;
    drill_fields: [detail*, count_invoices_paid]
  }

  measure: sum_invoice_paid_amount_usd {
    group_label: "Payment Measures"
    description: "Sum of invoice [$] amount paid for an organization"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.invoice_paid_amount_usd ;;
    drill_fields: [detail*, sum_invoice_paid_amount_usd]
  }

  measure: sum_gmv_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
    drill_fields: [detail*, sum_gmv_amount_usd]
  }

  measure: sum_gmv_paid_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_paid_amount_usd ;;
    drill_fields: [detail*, sum_gmv_paid_amount_usd]
  }

  measure: sum_gmv_processing_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_processing_amount_usd ;;
    drill_fields: [detail*, sum_gmv_processing_amount_usd]
  }

  measure: sum_gmv_pending_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_pending_amount_usd ;;
    drill_fields: [detail*, sum_gmv_pending_amount_usd]
  }

  measure: sum_gmv_open_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_open_amount_usd ;;
    drill_fields: [detail*, sum_gmv_open_amount_usd]
  }

  measure: sum_saas_revenue_usd {
    group_label: "Revenue Measures"
    description: "Sum of total SAAS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = SaaS Subscription."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.saas_revenue_usd ;;
    drill_fields: [detail*, sum_saas_revenue_usd]
  }

  measure: sum_service_revenue_usd {
    group_label: "Revenue Measures"
    description: "Sum of total Service revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = Services."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.service_revenue_usd ;;
    drill_fields: [detail*, sum_service_revenue_usd]
  }

  measure: sum_revenue_usd {
    group_label: "Revenue Measures"
    description: "Sum of total revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.revenue_usd ;;
    drill_fields: [detail*, sum_revenue_usd]
  }

  measure: sum_mrr_usd {
    group_label: "Revenue Measures"
    description: "Sum of total MRR recognized for an organization, revenue where is_mrr = true.

    Monthly Recurring Revenue (MRR) is the money we expect to make from our subscription services each month. It shows our regular income from ongoing subscriptions, excluding one-time fees and variable charges."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd ;;
    drill_fields: [detail*, sum_mrr_usd]
  }

  measure: sum_arr_usd {
    group_label: "Revenue Measures"
    description: "Sum of total ARR recognized for an organization, revenue where is_arr = true and multiplied by 12.

    Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.arr_usd ;;
    drill_fields: [detail*, sum_arr_usd]
  }


  measure: count_distinct_organizations_generating_revenue {
    group_label: "Organization Measures"
    description: "Distinct count of organizations that had at least one contract generating revenue in the user-defined time period"
    filters: [is_organization_generating_revenue_monthly: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_generating_revenue, count_contracts_generating_revenue, sum_revenue_usd]
  }

  measure: count_contracts_generating_revenue {
    group_label: "Contract Measures"
    description: "Sum of contracts that generated revenue above $0 in a given month"
    type: sum
    sql: ${TABLE}.contracts_generating_revenue ;;
    drill_fields: [detail*, count_contracts_generating_revenue, sum_revenue_usd]
  }

  measure: count_distinct_organizations_active {
    group_label: "Organization Measures"
    description: "Distinct count of organizations that are active in the user-defined time period, meaning the organization had either SaaS revenue, Service Revenue, or Contracts Active above 0 in that period"
    filters: [is_organization_active_monthly: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_active]
  }

  measure: count_distinct_organizations_active_contracts {
    group_label: "Organization Measures"
    description: "Distinct count of organizations that had active_contract NOT NULL in the user defined time period"
    type: count_distinct
    sql:  case when ${TABLE}.contracts_active_monthly is not null then ${organization_id} end;;
    drill_fields: [detail*, count_distinct_organizations_active_contracts]
  }

  measure: count_distinct_organizations_gen_saas_service_revenue {
    group_label: "Organization Measures"
    description: "Distinct count of organizations that generated SaaS revenue or Service Revenue in the user-defined time period"
    type: count_distinct
    filters: [is_organization_generating_saas_service_revenue_monthly: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_gen_saas_service_revenue]
  }

  measure: count_distinct_organizations_payable {
    group_label: "Organization Measures"
    description: "Distinct count of organizations that had at least one contract with an issued/payable invoice in the user-defined time period"
    type: count_distinct
    filters: [is_organization_payable_monthly: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_payable]
  }

#}

##################
#---- Parameter ----#
##################
#{

  parameter: grouping_option_param {
    view_label: "Parameters"
    type: unquoted
    allowed_value: {
      label: "Aggregate"
      value: "aggregate"
    }
    allowed_value: {
      label: "Business Unit"
      value: "business_unit"
    }
    allowed_value: {
      label: "Primary Product Code"
      value: "primary_product_code"
    }
  }

  parameter: date_granularity_param {
    type: unquoted
    allowed_value: {value: "Daily"}
    allowed_value: {value: "Weekly"}
    allowed_value: {value: "Monthly"}
    allowed_value: {value: "Quarterly"}
    allowed_value: {value: "Yearly"}
  }

#}


##################
#---- Dynamic Behavior ----#
##################
#{

  dimension: grouping_option_dynamic {
    group_label: "Dynamic Dimensions"
    description: ""
    type: string
    sql:
      {% if grouping_option_param._parameter_value == "aggregate" %}
        'Aggregate'
      {% elsif grouping_option_param._parameter_value == "business_unit" %}
        ${business_unit}
      {% elsif grouping_option_param._parameter_value == "primary_product_code" %}
        ${primary_product_code}
      {% else %}
        'Aggregate'
      {% endif %} ;;
  }

  dimension: date_granularity_dynamic{
    group_label: "Date Dimensions Dynamic"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label: "{%
    if date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Quarterly' %}Quarters{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Yearly' %}Years{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Monthly' %}Months{%
    else %}Date Granularity Dynamic{%
    endif %}"
    sql:
    {% if date_granularity_param._parameter_value == 'Monthly' %}
      ${date_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${date_quarter}
    {% elsif date_granularity_param._parameter_value == 'Yearly' %}
      ${date_year}
    {% else %}
      ${date_date}
    {% endif %} ;;
  }

#}

}
