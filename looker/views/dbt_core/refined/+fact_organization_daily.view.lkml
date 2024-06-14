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
    drill_fields: [detail*]
  }

  measure: count_distinct_organizations {
    group_label: "Organization Measures"
    description: "Unique count of organizations"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
  }

  measure: count_unique_organizations_active {
    group_label: "Organization Measures"
    description: "Unique number of organizations that are active in a specified period. Active is defined as having revenue or contracts active > 0."
    type: count_distinct
    filters: [is_organization_active_daily: "yes"]
    sql: ${organization_id} ;;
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
  }

  measure: count_engage_plugins_active_eom {
    group_label: "Product Usage Measures"
    description: "Distinct count of engage plugins with a status = active on a given day"
    type: sum
    filters: [is_month_last_day_or_now_enahnced: "yes"]
    sql: ${TABLE}.engage_plugins_active_daily ;;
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
  }

  measure: count_csat_reviews_submitted_bad {
    group_label: "Engagement Measures"
    description: "Count of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_bad ;;
  }

  measure: count_csat_reviews_submitted_neutral {
    group_label: "Engagement Measures"
    description: "Count of CSAT reviews recorded with a `neutral` rating for an organization in a given time period. This metric is tracked by the day of submission."
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_neutral ;;
  }

  measure: count_terminations_executed {
    group_label: "Contract Measures"
    description: "Count of terminations executed by an organization in given time period. This is captured across all contacts types."
    type: sum
    sql: ${TABLE}.terminations_executed ;;
  }

  measure: count_terminations_addressable_executed {
    group_label: "Contract Measures"
    description: "Count of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type."
    type: sum
    sql: ${TABLE}.terminations_addressable_executed ;;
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
  }

  measure: sum_gmv_paid_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_paid_amount_usd ;;
  }

  measure: sum_gmv_processing_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_processing_amount_usd ;;
  }

  measure: sum_gmv_pending_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_pending_amount_usd ;;
  }

  measure: sum_gmv_open_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_open_amount_usd ;;
  }

  measure: sum_saas_revenue_usd {
    group_label: "Revenue Measures"
    description: "Sum of total SAAS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where is_saas = TRUE."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.saas_revenue_usd ;;
    drill_fields: [detail*, sum_saas_revenue_usd]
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
  }

  measure: sum_arr_usd {
    group_label: "Revenue Measures"
    description: "Sum of total ARR recognized for an organization, revenue where is_arr = true and multiplied by 12.

    Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.arr_usd ;;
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
#----KPI Parameter ----#
##################
#{

  parameter: fact_organization_kpi_selector {
    view_label: "Parameters"
    type: unquoted
    allowed_value: {
      label: "Zendesk Tickets Created"
      value: "zendesk_tickets"
    }
    allowed_value: {
      label: "Revenue USD"
      value: "revenue_usd"
    }
    allowed_value: {
      label: "CSAT Reviews Submitted"
      value: "reviews_submitted"
    }
    allowed_value: {
      label: "ARR USD"
      value: "arr_usd"
    }
    allowed_value: {
      label: "GMV USD"
      value: "gmv_usd"
    }
    allowed_value: {
      label: "Organizations Active"
      value: "organizations_active"
    }
    allowed_value: {
      label: "GP Migrations"
      value: "gp_migrations"
    }
    allowed_value: {
      label: "Contracts Active EOM"
      value: "contracts_active"
    }
    allowed_value: {
      label: "Engage Plugins Active EOM"
      value: "enagge_plugins_active"
    }
  }

  measure: kpi_dynamic {
    group_label: "Dynamic KPI Measures"
    description: "Dynamic KPI field to switch between different KPI metrics"
    label: "{%
    if fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'zendesk_tickets' %}Zendesk Tickets Created{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'revenue_usd' %}Revenue USD{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'reviews_submitted' %}CSAT Reviews Submitted{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'arr_usd' %}ARR USD{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'gmv_usd' %}GMV USD{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'organizations_active' %}Organizations Active{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'gp_migrations' %}GP Migrations{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'contracts_active' %}Avg Contracts Active Daily{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'enagge_plugins_active' %}Avg Engage Plugins Active Daily{%
    else %}KPI Dynamic{%
    endif %}"
    type: number
    sql:
      {% if fact_organization_kpi_selector._parameter_value == "zendesk_tickets" %}
        ${count_zd_tickets_created}
      {% elsif fact_organization_kpi_selector._parameter_value == "revenue_usd" %}
        ${sum_revenue_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "reviews_submitted" %}
        ${count_csat_reviews_submitted}
      {% elsif fact_organization_kpi_selector._parameter_value == "arr_usd" %}
        ${sum_arr_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "gmv_usd" %}
        ${sum_gmv_amount_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "organizations_active" %}
        ${count_unique_organizations_active}
      {% elsif fact_organization_kpi_selector._parameter_value == "contracts_active" %}
        ${count_contracts_active_eom}
      {% elsif fact_organization_kpi_selector._parameter_value == "enagge_plugins_active" %}
        ${count_engage_plugins_active_eom}
      {% else %}
        ${sum_revenue_usd}
      {% endif %} ;;
  }

#}





  dimension: dynamic_date_field{
    group_label: "Date Dimensions Dynamic"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label: "{%
    if parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Quarterly' %}Quarters{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Yearly' %}Years{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Monthly' %}Months{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Weekly' %}Weeks{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Daily' %}Days{%
    else %}Dynamic Date Field{%
    endif %}"
    sql:
    {% if parameters.date_granularity_param._parameter_value == 'Daily' %}
      ${date_date}
    {% elsif parameters.date_granularity_param._parameter_value == 'Weekly' %}
      ${date_week}
    {% elsif parameters.date_granularity_param._parameter_value == 'Monthly' %}
      ${date_month}
    {% elsif parameters.date_granularity_param._parameter_value == 'Quarterly' %}
      ${date_quarter}
    {% elsif parameters.date_granularity_param._parameter_value == 'Yearly' %}
      ${date_year}
    {% else %}
      ${date_date}
    {% endif %} ;;
  }

##################
#----Period over Period Parameter ----#
##################
#{

  dimension: created_month_of_quarter_advanced {
    group_label: "Date Dimensions"
    label: "Month of Quarter"
    type: number
    sql:
      case
        when ${date_month_num} IN (1,4,7,10) THEN 1
        when ${date_month_num} IN (2,5,8,11) THEN 2
        else 3
      end
    ;;
  }

  dimension_group: selected_reference_date {
    type: time
    hidden: yes
    timeframes: [raw,hour,date,week,month,month_name,month_num,year,hour_of_day,day_of_week_index,day_of_month,day_of_year]
    sql: {% date_start parameters.select_reference_date_advanced %} ;;
  }

  dimension: selected_reference_date_month_of_quarter_advanced {
    type: number
    hidden: yes
    sql:
      CASE
        WHEN ${selected_reference_date_month_num} IN (1,4,7,10) THEN 1
        WHEN ${selected_reference_date_month_num} IN (2,5,8,11) THEN 2
        ELSE 3
      END
    ;;
  }

  dimension: is_to_date_advanced {
    type: yesno
    hidden: yes
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == 'ytd' %}true
      {% else %}
        {% if parameters.apply_to_date_filter_advanced._parameter_value == 'true' %}
          {% if parameters.select_timeframe_advanced._parameter_value == 'week' %}
            ${date_day_of_week_index} <= ${selected_reference_date_day_of_week_index}
          {% elsif parameters.select_timeframe_advanced._parameter_value == 'day' %}
            ${date_hour_of_day} <= ${selected_reference_date_hour_of_day}
          {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
            ${created_month_of_quarter_advanced} <= ${selected_reference_date_month_of_quarter_advanced}
          {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
            ${date_day_of_year} <= ${selected_reference_date_day_of_year}
          {% else %}
            ${date_day_of_month} <= ${selected_reference_date_day_of_month}
          {% endif %}
        {% else %} true
        {% endif %}
      {% endif %}
    ;;
  }

  dimension: selected_dynamic_timeframe_advanced  {
    label_from_parameter: parameters.select_timeframe_advanced
    type: string
    hidden: yes
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == 'day' %}
        ${date_date}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'week' %}
        ${date_week}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
        ${date_year}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
        ${date_quarter}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'ytd' %}
        CONCAT('YTD (',${date_year},'-',${parameters.selected_reference_date_default_today_advanced_month_num},'-',${parameters.selected_reference_date_default_today_advanced_day_of_month},')')
      {% else %}
        ${date_month}
      {% endif %}
    ;;
  }

  dimension: selected_dynamic_day_of_advanced  {
    group_label: "Date Dimensions Dynamic"
    label: "{%
    if parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'month' %}Day of Month{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'week' %}Day of Week{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'day' %}Hour of Day{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'year' %}Months{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'quarter' %}Month of Quarter{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'ytd' %}Day of Year{%
    else %}Selected Dynamic Timeframe Granularity{%
    endif %}"
    order_by_field: fact_organization_daily.selected_dynamic_day_of_sort_advanced
    type: string
    sql:
    {% if parameters.select_timeframe_advanced._parameter_value == 'day' %}
      ${date_hour_of_day}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'week' %}
      ${date_day_of_week}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
      ${date_month_name}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
      ${created_month_of_quarter_advanced}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'ytd' %}
      ${date_day_of_year}
    {% else %}
      ${date_day_of_month}
    {% endif %}
    ;;
  }

  dimension: selected_dynamic_day_of_sort_advanced  {
    hidden: yes
    label_from_parameter: parameters.select_timeframe_advanced
    type: number
    sql:
    {% if parameters.select_timeframe_advanced._parameter_value == 'day' %}
      ${date_hour_of_day}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'week' %}
      ${date_day_of_week_index}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
      ${date_month_num}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
      ${created_month_of_quarter_advanced}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'ytd' %}
      ${date_day_of_year}
    {% else %}
      ${date_day_of_month}
    {% endif %}
    ;;
  }


  #####  CURRENT/REFERENCE [Timeframe] VS PREVIOUS [Timeframe]

  dimension: current_vs_previous_period_advanced {
    group_label: "Date Dimensions Dynamic"
    description: "Use this dimension along with \"Select Timeframe\", \"Select Reference Date\", \"To Date\" and \"Select Comparison\" filters"
    label: "Current vs Previous Period"
    type: string
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == "ytd" %}
        case
          when ${date_date} BETWEEN date_trunc(year, ${parameters.selected_reference_date_default_today_advanced_raw}) and ${parameters.selected_reference_date_default_today_advanced_date}
            then ${selected_dynamic_timeframe_advanced}
          when ${date_date} BETWEEN date_trunc(year, dateadd(year, -1,${parameters.selected_reference_date_default_today_advanced_raw})) and dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_date})
            then ${selected_dynamic_timeframe_advanced}
          else null
        end
      {% else %}
        {% if parameters.select_comparison._parameter_value == "year" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then ${selected_dynamic_timeframe_advanced}
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then ${selected_dynamic_timeframe_advanced}
          end
        {% elsif parameters.select_comparison._parameter_value == "period" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then ${selected_dynamic_timeframe_advanced}
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd({% parameter parameters.select_timeframe_advanced %}, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then ${selected_dynamic_timeframe_advanced}
          end
        {% endif %}
      {% endif %}
      ;;
  }


  dimension: current_vs_previous_period_hidden_advanced {
    description: "Hide this measure so that it doesn't appear in the field picket and use it to filter measures (since the values are static)"
    label: "Current vs Previous Period (Hidden - for measure only)"
    type: string
    hidden: yes
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == "ytd" %}
        case
          when ${date_raw} BETWEEN date_trunc(year, ${parameters.selected_reference_date_default_today_advanced_raw}) and ${parameters.selected_reference_date_default_today_advanced_raw}
            then 'reference'
          when ${date_raw} BETWEEN date_trunc(year, dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_raw})) and dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_date})
            then 'comparison'
          else null
        end
      {% else %}
        {% if parameters.select_comparison._parameter_value == "year" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then 'reference'
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then 'comparison'
          end
        {% elsif parameters.select_comparison._parameter_value == "period" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then 'reference'
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd({% parameter parameters.select_timeframe_advanced %}, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then 'comparison'
          end
        {% endif %}
      {% endif %}
    ;;
  }

#}

}
