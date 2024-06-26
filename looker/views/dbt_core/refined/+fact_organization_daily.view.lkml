include: "/looker/views/dbt_core/base/fact_organization_daily.view.lkml"

view: +fact_organization_daily {


##################
#----Custom Dimension----#
##################

#{

  dimension: is_month_last_day_or_now_enahnced {
    hidden: yes
    type: yesno
    sql: case when ${is_month_last_day_or_now} = 1 or ${date_date} = current_date - interval '1 day' then true else false end ;;
  }

#}

##################
#----CORE MEASURES----#
##################

#{
  measure: count_organizations {
    group_label: "Organization Measures"
    description: "Total count of organizations"
    type: count
    drill_fields: [detail*, count_organizations]
  }

  measure: count_distinct_organizations {
    group_label: "Organization Measures"
    description: "Unique count of organizations"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations]
  }

  measure: count_distinct_organizations_gen_saas_service_revenue {
    group_label: "Organization Measures"
    description: "Unique count of organizations that generated SaaS or service revenue in a given time period"
    type: count_distinct
    filters: [is_organization_generating_saas_services_revenue_daily: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_gen_saas_service_revenue]
  }

  measure: count_distinct_organizations_active {
    group_label: "Organization Measures"
    description: "Unique number of organizations that are active in a specified period. Active is defined as having revenue or contracts active > 0."
    type: count_distinct
    filters: [is_organization_active_daily: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*, count_distinct_organizations_active]
  }

  measure: count_contracts_active_daily {
    group_label: "Contract Measures"
    description: "Distinct count of contracts active for an organization in a given day. This is captured across all contract types and based on a contracts activation and deactivation dates."
    type: sum
    sql: ${TABLE}.contracts_active_daily ;;
    drill_fields: [detail*, count_contracts_active_daily]
  }

  measure: count_contracts_active_eom {
    group_label: "Contract Measures"
    description: "Distinct count of contracts active for an organization on the last day of a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
    type: sum
    filters: [is_month_last_day_or_now_enahnced: "yes"]
    sql: ${TABLE}.contracts_active_daily ;;
    drill_fields: [detail*, count_contracts_active_eom]
  }

  measure: count_contracts_new_daily {
    group_label: "Contract Measures"
    description: "Distinct count of new contracts for an organization in a given day. This is across all contract types. New is defined as a contract within the same calendar month as activation."
    type: sum
    sql: ${TABLE}.contracts_new_daily ;;
    drill_fields: [detail*, count_contracts_new_daily]
  }

  measure: count_contracts_new_eom {
    group_label: "Contract Measures"
    description: "Distinct count of new contracts for an organization in a given day. This is across all contract types. New is defined as a contract within the same calendar month as activation."
    type: sum
    filters: [is_month_last_day_or_now_enahnced: "yes"]
    sql: ${TABLE}.contracts_new_daily ;;
    drill_fields: [detail*, count_contracts_new_eom]
  }

  measure: count_engage_plugins_active_daily {
    group_label: "Product Usage Measures"
    description: "Distinct count of engage plugins with a status = active on a given day"
    type: sum
    sql: ${TABLE}.engage_plugins_active_daily ;;
    drill_fields: [detail*, count_engage_plugins_active_daily]
  }

  measure: count_engage_plugins_active_eom {
    group_label: "Product Usage Measures"
    description: "Distinct count of engage plugins with a status = active on a given day"
    type: sum
    filters: [is_month_last_day_or_now_enahnced: "yes"]
    sql: ${TABLE}.engage_plugins_active_daily ;;
    drill_fields: [detail*, count_engage_plugins_active_eom]
  }

  measure: count_csat_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted ;;
    drill_fields: [detail*, count_csat_reviews_submitted, count_csat_reviews_submitted_good, count_csat_reviews_submitted_bad, count_csat_reviews_submitted_neutral]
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
    description: "Count of CSAT reviews recorded with a `neutral` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_neutral ;;
    drill_fields: [detail*, count_csat_reviews_submitted_neutral]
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

  measure: count_zd_tickets_created {
    group_label: "Engagement Measures"
    description: "Count of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status."
    type: sum
    sql: ${TABLE}.zd_tickets_created ;;
    drill_fields: [detail*, count_zd_tickets_created]
  }

  measure: count_invoices_paid {
    group_label: "Payment Measures"
    description: "Count of invoices paid for an organization on a given day"
    type: sum
    sql: ${TABLE}.invoices_paid ;;
    drill_fields: [detail*, count_invoices_paid, sum_invoice_paid_amount_usd]
  }

  measure: sum_invoice_paid_amount_usd {
    group_label: "Payment Measures"
    description: "Sum of invoice [$] amount paid for an organization on a given day"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.invoice_paid_amount_usd ;;
    drill_fields: [detail*, count_invoices_paid, sum_invoice_paid_amount_usd]
  }

  measure: sum_gmv_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
    drill_fields: [detail*, sum_gmv_amount_usd]
  }

  measure: sum_gmv_paid_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_paid_amount_usd ;;
    drill_fields: [detail*, sum_gmv_paid_amount_usd]
  }

  measure: sum_gmv_processing_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_processing_amount_usd ;;
    drill_fields: [detail*, sum_gmv_processing_amount_usd]
  }

  measure: sum_gmv_pending_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_pending_amount_usd ;;
    drill_fields: [detail*, sum_gmv_pending_amount_usd]
  }

  measure: sum_gmv_open_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_open_amount_usd ;;
    drill_fields: [detail*, sum_gmv_open_amount_usd]
  }

  measure: sum_saas_revenue_usd {
    group_label: "Revenue Measures"
    description: "Sum of total SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = SaaS Subscription."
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
    drill_fields: [detail*, mrr_usd]
  }

  measure: sum_arr_usd {
    group_label: "Revenue Measures"
    description: "Sum of total ARR recognized for an organization, revenue where is_arr = true and multiplied by 12.

    Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.arr_usd ;;
    drill_fields: [detail*, arr_usd]
  }

#}

###############################################
#----Deel HR MEASURES & Custom Dimensions ----#
###############################################

  dimension: number_of_features_used {
    group_label: "Deel HR Dimensions"
    description: "How many features an organization used in the specified period"
    type: number
    sql:  (
          iff(${fact_organization_daily.is_custom_data_reports_used_on_date} = 'yes',1,0)+
          iff(${fact_organization_daily.is_custom_fields_used_on_date}='yes',1,0)+
          iff(${fact_organization_daily.is_dashboards_used_on_date}='yes',1,0)+
          iff(${fact_organization_daily.is_org_chart_used_on_date}='yes',1,0)+
          iff(${fact_organization_daily.is_time_offs_used_on_date}='yes',1,0)+
          iff(${fact_organization_daily.is_workflow_used_on_date}='yes',1,0)+
          iff(${fact_organization_daily.is_mass_edits_used_on_date}='yes',1,0)+
          iff(${fact_organization_daily.are_direct_employees_onboarded_on_date}='yes',1,0)+
          iff(${fact_organization_daily.are_direct_employees_logged_in_on_date}='yes',1,0)+
          iff(${fact_organization_daily.are_direct_employees_offboarded_on_date}='yes',1,0)
          ) ;;
  }


  measure: count_direct_employees_onboarded {
    group_label: "Deel HR Measures"
    description: "The sum of the onboarded workers per date"
    type: sum
    sql: ${TABLE}.count_direct_employees_onboarded ;;
  }

  measure: count_direct_employees {
    group_label: "Deel HR Measures"
    description: "The sum of the active workers per date"
    type: sum
    sql: ${TABLE}.count_direct_employees ;;
  }

  measure: count_direct_employees_offboarded {
    group_label: "Deel HR Measures"
    description: "The sum of the offboarding workers per date"
    type: sum
    sql: ${TABLE}.count_direct_employees_offboarded ;;
  }

  measure: count_direct_employees_logged_in {
    group_label: "Deel HR Measures"
    description: "Direct employees logged per date"
    type: sum
    sql: ${TABLE}.count_direct_employees_logged_in ;;
  }

  measure: count_org_chart {
    group_label: "Deel HR Measures"
    description: "Count of Org chart feature used per date"
    type: sum
    sql: ${TABLE}.count_org_chart ;;
  }

  measure: count_direct_employees_onboarded {
    group_label: "Deel HR Measures"
    description: "Count of Direct employees onboarded per date"
    type: sum
    sql: ${TABLE}.count_direct_employees_onboarded ;;
  }

  measure: count_dashboards {
    group_label: "Deel HR Measures"
    description: "Count of Dashboards feature used per date"
    type: sum
    sql: ${TABLE}.count_dashboards ;;
  }

  measure: count_custom_data_reports {
    group_label: "Deel HR Measures"
    description: "Count of Reports feature used per date"
    type: sum
    sql: ${TABLE}.count_custom_data_reports ;;
  }

  measure: count_mass_edits {
    group_label: "Deel HR Measures"
    description: "Count of Mass edits feature used per date"
    type: sum
    sql: ${TABLE}.count_mass_edits ;;
  }

  measure: count_time_offs {
    group_label: "Deel HR Measures"
    description: "Count of Time off feature used per date"
    type: sum
    sql: ${TABLE}.count_time_offs ;;
  }

  measure: count_workflows {
    group_label: "Deel HR Measures"
    description: "Count of Workflows feature used per date"
    type: sum
    sql: ${TABLE}.count_workflows_used ;;
  }

  measure: count_custom_fields {
    group_label: "Deel HR Measures"
    description: "Count of Custom fields feature used per date"
    type: sum
    sql: ${TABLE}.count_custom_fields ;;
  }

  measure: count_organizations_used_custom_data_reports {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that used Custom Data Reports on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_custom_data_reports_used_on_date: "Yes"]
  }

  measure: count_organizations_used_custom_fields {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that used Custom Fields on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_custom_fields_used_on_date: "Yes"]
  }

  measure: count_organizations_used_dashboards {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that used Analytics Dashboards on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_dashboards_used_on_date: "Yes"]
  }

  measure: count_organizations_used_mass_edit {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that used Mass Edit on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_mass_edits_used_on_date: "Yes"]
  }

  measure: count_organizations_used_org_chart {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that used Org Chart on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_org_chart_used_on_date: "Yes"]
  }

  measure: count_organizations_used_time_off {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that used Time Off on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_time_offs_used_on_date: "Yes"]
  }

  measure: count_organizations_used_workflow {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that used Workflow Automation on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_workflow_used_on_date: "Yes"]
  }

  measure: count_organizations_direct_employee_logged_in {
    group_label: "Deel HR Measures"
    description: "Count of Organizations where a Direct Employee logged in on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [are_direct_employees_logged_in_on_date: "Yes"]
  }

  measure: count_organizations_feature_active_on_date {
    group_label: "Deel HR Measures"
    description: "Count of Organizations which had any of the Deel HR features used on a given date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_deel_hr_feature_active_on_date: "Yes"]
  }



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
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Weekly' %}Weeks{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Daily' %}Days{%
    else %}Date Granularity Dynamic{%
    endif %}"
    sql:
    {% if date_granularity_param._parameter_value == 'Daily' %}
      ${date_date}
    {% elsif date_granularity_param._parameter_value == 'Weekly' %}
      ${date_week}
    {% elsif date_granularity_param._parameter_value == 'Monthly' %}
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
