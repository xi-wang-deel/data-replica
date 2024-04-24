include: "/looker/views/dbt_core/base/fact_organization_daily.view.lkml"

view: +fact_organization_daily {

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
    filters: [is_organization_active: "yes"]
    sql: ${organization_id} ;;
  }

  measure: count_contracts_active {
    group_label: "Contract Measures"
    description: "Count of contracts active for an organization"
    type: sum
    sql: ${TABLE}.contracts_active ;;
    drill_fields: [detail*, count_contracts_active]
  }

  measure: count_engage_plugins_active {
    group_label: "Product Usage Measures"
    description: "Count of Deel Engage Plugins active"
    type: sum
    sql: ${TABLE}.engage_plugins_active ;;
  }

  measure: count_equities_created {
    group_label: "Product Usage Measures"
    description: "Count of Equity records created in the specified period"
    type: sum
    sql: ${TABLE}.equities_created ;;
  }

  measure: count_api_calls_requested {
    group_label: "Product Usage Measures"
    description: "Count of API calls made by an organization"
    type: sum
    sql: ${TABLE}.api_calls_requested ;;
  }

  measure: count_addons_active {
    group_label: "Contract Measures"
    description: "Count of contracts with an active Add-on for an organization"
    type: sum
    sql: ${TABLE}.addons_active ;;
  }

  measure: count_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.reviews_submitted ;;
    drill_fields: [detail*, count_reviews_submitted, count_good_reviews_submitted, count_bad_reviews_submitted, count_neutral_reviews_submitted]
  }

  measure: count_good_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of Good CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.good_reviews_submitted ;;
  }

  measure: count_bad_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of Bad CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.bad_reviews_submitted ;;
  }

  measure: count_neutral_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of Nuetral CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.neutral_reviews_submitted ;;
  }

  measure: count_terminations_executed {
    group_label: "Contract Measures"
    description: "Count of contract terminations (completed) for an organization. This included both IC and EOR terminations."
    type: sum
    sql: ${TABLE}.terminations_executed ;;
  }

  measure: count_terminations_addressable_executed {
    group_label: "Contract Measures"
    description: "Count of terminations completed, and having a value of TRUE for is_addressable"
    type: sum
    sql: ${TABLE}.terminations_addressable_executed ;;
  }

  measure: count_eor_contracts_gp_migrated {
    group_label: "Contract Measures"
    description: "Count of EOR contracts migrated to GP for an organization, we utilize the migration date to capture this activity"
    type: sum
    sql: ${TABLE}.eor_contracts_gp_migrated ;;
  }

  measure: count_deel_cards_active {
    group_label: "Product Usage Measures"
    description: ""
    type: sum
    sql: ${TABLE}.deel_cards_active ;;
  }

  measure: count_deel_advances_used {
    group_label: "Product Usage Measures"
    description: ""
    type: sum
    sql: ${TABLE}.deel_advances_used ;;
  }

  measure: count_zd_tickets_created {
    group_label: "Engagement Measures"
    description: "Count of Zendesk tickets created for an organization"
    type: sum
    sql: ${TABLE}.zd_tickets_created ;;
    drill_fields: [detail*, count_zd_tickets_created]
  }

  measure: count_invoices_paid {
    group_label: "Payment Measures"
    description: "Count of invoices paid for an organization"
    type: sum
    sql: ${TABLE}.invoices_paid ;;
    drill_fields: [detail*, count_invoices_paid, sum_amount_usd_paid]
  }

  measure: sum_amount_usd_paid {
    group_label: "Payment Measures"
    description: "Sum of the invoice amount paid for an organization (in usd)"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.amount_usd_paid ;;
    drill_fields: [detail*, count_invoices_paid, sum_amount_usd_paid]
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

  measure: sum_revenue_usd {
    group_label: "Revenue Measures"
    description: "Sum of total revenue recognized for an organization"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.revenue_usd ;;
    drill_fields: [detail*, sum_revenue_usd]
  }

  measure: sum_mrr_usd {
    group_label: "Revenue Measures"
    description: "Sum of total MRR recognized for an organization, revenue where is_mrr = true"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd ;;
  }

  measure: sum_arr_usd {
    group_label: "Revenue Measures"
    description: "Sum of total ARR recognized for an organization, revenue where is_arr = true and multiplied by 12"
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

  measure: count_organizations_setup_active_on_date {
    group_label: "Deel HR Measures"
    description: "Count of Organizations where that had already reached Setup Moment on a given date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_hr_setup_active_on_date: "Yes"]
  }

  measure: count_organizations_aha_active_on_date {
    group_label: "Deel HR Measures"
    description: "Count of Organizations where that had already reached AHA Moment on a given date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_hr_aha_active_on_date: "Yes"]
  }

  measure: count_organizations_habit_active_on_date {
    group_label: "Deel HR Measures"
    description: "Count of Organizations where that had already reached AHA Moment on a given date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_hr_habit_active_on_date: "Yes"]
  }

  measure: count_organizations_feature_active_on_date {
    group_label: "Deel HR Measures"
    description: "Count of Organizations which had any of the Deel HR features used on a given date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_deel_hr_feature_active_on_date: "Yes"]
  }


##################
#----Active Contract Dynamic Behavior ----#
##################
#{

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

  dimension: contracts_active_eow {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given week, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_week_last_day_or_now} = true, ${contracts_active}, 0) ;;
  }

  dimension: contracts_active_eom {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given month, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_month_last_day_or_now} = true, ${contracts_active}, 0) ;;
  }

  dimension: contracts_active_eoq {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given quarter, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_quarter_last_day_or_now} = true, ${contracts_active}, 0) ;;
  }

  dimension: contracts_active_eoy {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given year, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_year_last_day_or_now} = true, ${contracts_active}, 0) ;;
  }

  measure: count_contracts_active_dynamic {
    group_label: "Contract Measures"
    description: "Dynamic field to select either contracts active by day, end of week (EOW), EOM, EOQ, and EOY"
    label: "{%
    if parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Quarterly' %}Count Contracts Active EOQ{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Yearly' %}Count Contracts Active EOY{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Monthly' %}Count Contracts Active EOM{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Weekly' %}Count Contracts Active EOW{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Daily' %}Count Contracts Active{%
    else %}Count Contracts Active Dynamic{%
    endif %}"
    type: sum
    sql:
        {% if parameters.date_granularity_param._parameter_value == 'Daily' %}
          ${contracts_active}
        {% elsif parameters.date_granularity_param._parameter_value == 'Weekly' %}
          ${contracts_active_eow}
        {% elsif parameters.date_granularity_param._parameter_value == 'Monthly' %}
          ${contracts_active_eom}
        {% elsif parameters.date_granularity_param._parameter_value == 'Quarterly' %}
          ${contracts_active_eoq}
        {% elsif parameters.date_granularity_param._parameter_value == 'Yearly' %}
          ${contracts_active_eoy}
        {% else %}
          ${contracts_active}
        {% endif %} ;;
  }



  dimension: engage_plugins_active_eow {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given week, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_week_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
  }

  dimension: engage_plugins_active_eom {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given month, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_month_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
  }

  dimension: engage_plugins_active_eoq {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given quarter, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_quarter_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
  }

  dimension: engage_plugins_active_eoy {
    group_label: "Contract Measures"
    description: "Number of contracts active for an organization on the last day of a given year, or the current day"
    type: number
    hidden: yes
    sql: iff(${is_year_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
  }

  measure: count_enage_plugins_active_dynamic {
    group_label: "Product Usage Measures"
    description: "Dynamic field to select either engage plugins active by day, end of week (EOW), EOM, EOQ, and EOY"
    label: "{%
    if parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Quarterly' %}Count Engage Plugins Active EOQ{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Yearly' %}Count Engage Plugins Active EOY{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Monthly' %}Count Engage Plugins Active EOM{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Weekly' %}Count Engage Plugins Active EOW{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Daily' %}Count Engage Plugins Active{%
    else %}Count Engage Plugins Active Dynamic{%
    endif %}"
    type: sum
    sql:
        {% if parameters.date_granularity_param._parameter_value == 'Daily' %}
          ${engage_plugins_active}
        {% elsif parameters.date_granularity_param._parameter_value == 'Weekly' %}
          ${engage_plugins_active_eow}
        {% elsif parameters.date_granularity_param._parameter_value == 'Monthly' %}
          ${engage_plugins_active_eom}
        {% elsif parameters.date_granularity_param._parameter_value == 'Quarterly' %}
          ${engage_plugins_active_eoq}
        {% elsif parameters.date_granularity_param._parameter_value == 'Yearly' %}
          ${engage_plugins_active_eoy}
        {% else %}
          ${engage_plugins_active}
        {% endif %} ;;
  }


#}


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
      label: "Contracts Active"
      value: "contracts_active"
    }
    allowed_value: {
      label: "Equities Created"
      value: "equities_created"
    }
    allowed_value: {
      label: "API Requests"
      value: "api_requests"
    }
    allowed_value: {
      label: "Engage Plugins Active"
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
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'contracts_active' %}Contracts Active{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'equities_created' %}Equities Created{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'api_requests' %}API Requests{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'enagge_plugins_active' %}Engage Plugins Active{%
    else %}KPI Dynamic{%
    endif %}"
    type: number
    sql:
      {% if fact_organization_kpi_selector._parameter_value == "zendesk_tickets" %}
        ${count_zd_tickets_created}
      {% elsif fact_organization_kpi_selector._parameter_value == "revenue_usd" %}
        ${sum_revenue_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "reviews_submitted" %}
        ${count_reviews_submitted}
      {% elsif fact_organization_kpi_selector._parameter_value == "arr_usd" %}
        ${sum_arr_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "gmv_usd" %}
        ${sum_gmv_amount_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "organizations_active" %}
        ${count_unique_organizations_active}
      {% elsif fact_organization_kpi_selector._parameter_value == "gp_migrations" %}
        ${count_eor_contracts_gp_migrated}
      {% elsif fact_organization_kpi_selector._parameter_value == "contracts_active" %}
        ${count_contracts_active_dynamic}
      {% elsif fact_organization_kpi_selector._parameter_value == "equities_created" %}
        ${count_equities_created}
      {% elsif fact_organization_kpi_selector._parameter_value == "api_requests" %}
        ${count_api_calls_requested}
      {% elsif fact_organization_kpi_selector._parameter_value == "enagge_plugins_active" %}
        ${count_enage_plugins_active_dynamic}
      {% else %}
        ${sum_revenue_usd}
      {% endif %} ;;
  }

#}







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
