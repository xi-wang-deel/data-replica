view: fact_organization_daily {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_core.fact_organization_daily
  -- if prod -- analytics.dbt_core.fact_organization_daily
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:06/14/24;;
## Updated date:06/14/24;;
## Description:'

#       We have prepared a model at the granularity of date, organization, business unit, and primary product code. This modeling will aggregate many different data objects onto a single granularity for end-user consumption via our Looker Platform.

#       This model contains information pertaining to various domains, Contracts, CSAT, Invoices, HR, Revenue, etc. in the goal to define a SSOT to be used across the Data Platform.

#       You can find the logic for how we attribute dates and other key dimensions, like business units, to our KPI metrics in the document below:
#       https://docs.google.com/spreadsheets/d/1F6MkSszMy4if4JWB6m_X48_eNyOF6ksB5hZm2jG4zq8/edit#gid=1502819086

#       Notes:
#       - We utilize incremental modeling to fetch records from the intermediate layer. This means that we update the current and last completed month on each run. On Wednesdays and Sundays, we execute a full-refresh on the Core analytics tables.
#       - Some metrics are non-additive meaning that they are calculated at a specific granularity. Example being contracts_active_daily. For each Core aggregation, we will redefine these metrics at their specific grain.


# ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      organization_id,
      date_date,
      business_unit,
      primary_product_code
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    label: "Unique Key"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code."
  }

  dimension_group: date {
    group_label: "Date Dimensions"
    description: "Day that the activity occurred for a given organization"
    type: time
    timeframes: [raw, hour_of_day, date, day_of_month, day_of_week, day_of_week_index, day_of_year, week, month, month_name, month_num, quarter, quarter_of_year, year]
    sql: ${TABLE}.date ;;
  }

  dimension: is_week_last_day_or_now {
    label: "Is Week Last Day or Now"
    group_label: "Date Booleans"
    type: number
    sql: ${TABLE}.is_week_last_day_or_now ;;
    description: "Indicates if it's the last day of the week or the current date."
  }

  dimension: is_month_last_day_or_now {
    label: "Is Month Last Day or Now"
    group_label: "Date Booleans"
    type: number
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: is_quarter_last_day_or_now {
    label: "Is Quarter Last Day or Now"
    group_label: "Date Booleans"
    type: number
    sql: ${TABLE}.is_quarter_last_day_or_now ;;
    description: "Indicates if it's the last day of the quarter or the current date."
  }

  dimension: is_year_last_day_or_now {
    label: "Is Year Last Day or Now"
    group_label: "Date Booleans"
    type: number
    sql: ${TABLE}.is_year_last_day_or_now ;;
    description: "Indicates if it's the last day of the year or the current date."
  }

  dimension: organization_id {
    label: "Organization ID"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: account_id {
    hidden: yes
    label: "Account ID"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Identifier for an account in Salesforce"
  }

  dimension: account_owner_id {
    hidden: yes
    label: "Account Owner ID"
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: "Returns the account owner assigned to organization. This is sourced from Salesforce and relies on the assignment in a given month, coalescing with the first assigned owner. If both values are NULL, we add a value for no_owner_attributed."
  }

  dimension: business_unit {
    label: "Business Unit"
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "This field is under TESTING - Field to categorize data by different business categories within Deel        "
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "This field is under TESTING - Field to categorize data by different product types within different Business Unit categories within Deel          "
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region value from the country table, through organization's billing_country_code"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub region value from the country table, through organization's billing_country_code"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "Company segment from salesforce"
  }

  dimension: terminations_executed {
    hidden: yes
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_executed ;;
    description: "Number of terminations executed by an organization in given time period. This is captured across all contacts types."
  }

  dimension: terminations_addressable_executed {
    hidden: yes
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_addressable_executed ;;
    description: "Number of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type."
  }

  dimension: zd_tickets_created {
    hidden: yes
    label: "Zd Tickets Created"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.zd_tickets_created ;;
    description: "Number of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status."
  }

  dimension: invoices_paid {
    hidden: yes
    label: "Invoices Paid"
    group_label: "Payment Dimensions"
    type: number
    sql: ${TABLE}.invoices_paid ;;
    description: "Total number of invoices paid for an organization on a given day"
  }

  dimension: gmv_amount_usd {
    hidden: yes
    label: "Gmv Amount USD"
    group_label: "GMV Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices"
  }

  dimension: gmv_paid_amount_usd {
    hidden: yes
    label: "Gmv Paid Amount USD"
    group_label: "GMV Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_paid_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to paid invoices"
  }

  dimension: gmv_processing_amount_usd {
    hidden: yes
    label: "Gmv Processing Amount USD"
    group_label: "GMV Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_processing_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to processing invoices"
  }

  dimension: gmv_pending_amount_usd {
    hidden: yes
    label: "Gmv Pending Amount USD"
    group_label: "GMV Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_pending_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to pending invoices"
  }

  dimension: gmv_open_amount_usd {
    hidden: yes
    label: "Gmv Open Amount USD"
    group_label: "GMV Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_open_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to open invoices"
  }

  dimension: saas_revenue_usd {
    hidden:  yes
    label: "SaaS Revenue USD"
    group_label: "Revenue Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.saas_revenue_usd ;;
    description: "Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
  }

  dimension: service_revenue_usd {
    hidden:  yes
    label: "Service Revenue USD"
    group_label: "Revenue Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.service_revenue_usd ;;
    description: "Total amount of Service revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'Services'."
  }

  dimension: revenue_usd {
    hidden: yes
    label: "Revenue USD"
    group_label: "Revenue Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.revenue_usd ;;
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
  }

  dimension: mrr_usd {
    hidden: yes
    label: "MRR USD"
    group_label: "Revenue Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd ;;
    description: "Monthly Recurring Revenue (MRR) is the money we expect to make from our subscription services each month. It shows our regular income from ongoing subscriptions, excluding one-time fees and variable charges."
  }

  dimension: arr_usd {
    hidden: yes
    label: "ARR USD"
    group_label: "Revenue Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.arr_usd ;;
    description: "Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
  }

  dimension: is_custom_data_reports_used_on_date {
    label: "Is Custom Data Reports Used on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_custom_data_reports_used_on_date ;;
    description: "Boolean flag indicating whether custom data reports were accessed on the specified date."
  }

  dimension: is_custom_fields_used_on_date {
    label: "Is Custom Fields Used on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_custom_fields_used_on_date ;;
    description: "Shows whether custom fields were used by the organization on the specified date."
  }

  dimension: is_dashboards_used_on_date {
    label: "Is Dashboards Used on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_dashboards_used_on_date ;;
    description: "Indicates if dashboards were accessed by the organization on the specified date."
  }

  dimension: is_deel_hr_auto_enabled {
    label: "Is Deel Hr Auto Enabled"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_deel_hr_auto_enabled ;;
    description: "Indicates whether the auto-enable feature for Deel HR is activated for the organization."
  }

  dimension: is_deel_hr_enabled {
    label: "Is Deel Hr Enabled"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_deel_hr_enabled ;;
    description: "Has Deel Engage feature enabled?"
  }

  dimension: is_deel_hr_feature_active_on_date {
    label: "Is Deel Hr Feature Active on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_deel_hr_feature_active_on_date ;;
    description: "Boolean flag denoting if any Deel HR feature was active for the organization on the specified date."
  }

  dimension: is_mass_edits_used_on_date {
    label: "Is Mass Edits Used on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_mass_edits_used_on_date ;;
    description: "Reflects whether mass edits were performed by the organization on the specified date."
  }

  dimension: is_org_chart_used_on_date {
    label: "Is Org Chart Used on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_org_chart_used_on_date ;;
    description: "Indicates if the org chart feature was utilized by the organization on the specified date."
  }

  dimension: is_time_offs_used_on_date {
    label: "Is Time Offs Used on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_time_offs_used_on_date ;;
    description: "Shows if any time-off related features were used by the organization on the specified date."
  }

  dimension: is_workflow_used_on_date {
    label: "Is Workflow Used on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_workflow_used_on_date ;;
    description: "Boolean flag indicating if workflow features were used by the organization on the specified date."
  }

  dimension: is_deel_hr_active_on_date {
    label: "Is Deel HR Active on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.is_deel_hr_active_on_date ;;
    description: ""
  }

  dimension: are_direct_employees_logged_in_on_date {
    label: "Are Direct Employees Logged In on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.are_direct_employees_logged_in_on_date ;;
    description: "Boolean flag indicating if any direct employee logged in on the specified date."
  }

  dimension: are_direct_employees_offboarded_on_date {
    label: "Are Direct Employees Offboarded on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.are_direct_employees_offboarded_on_date ;;
    description: "Boolean flag showing whether any direct employees were offboarded on the specified date."
  }

  dimension: are_direct_employees_onboarded_on_date {
    label: "Are Direct Employees Onboarded on Date"
    group_label: "Deel HR Dimensions"
    type: yesno
    sql: ${TABLE}.are_direct_employees_onboarded_on_date ;;
    description: "Boolean flag indicating if any direct employees were onboarded on the specified date."
  }

  dimension: contracts_active_daily {
    hidden: yes
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_daily ;;
    description: "Distinct count of contracts active for an organization in a given day. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  dimension: contracts_new_daily {
    hidden: yes
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_new_daily ;;
    description: "Distinct count of new contracts for an organization in a given day. This is across all contract types. New is defined as a contract within the same calendar month as activation.          "
  }

  dimension: engage_plugins_active_daily {
    hidden: yes
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.engage_plugins_active_daily ;;
    description: "Total number of plugins with a status = active on a given day"
  }

  dimension: csat_reviews_submitted {
    hidden: yes
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted ;;
    description: "Total number of CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_good {
    hidden: yes
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_good ;;
    description: "Number of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_bad {
    hidden: yes
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_bad ;;
    description: "Number of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_neutral {
    hidden: yes
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_neutral ;;
    description: "Number of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: invoice_paid_amount_usd {
    hidden: yes
    group_label: "Payment Dimensions"
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.invoice_paid_amount_usd ;;
    description: "Invoice [$] amount paid for an organization on a given day"
  }

  dimension: is_organization_active_daily {
    hidden: yes
    group_label: "Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_organization_active_daily ;;
    description: "Returns TRUE is an organization has either saas_revenue, service_revenue, or contracts_active above that value of 0 on a given day."
  }

  dimension: is_organization_generating_saas_services_revenue_daily {
    hidden: yes
    group_label: "Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_organization_generating_saas_services_revenue_daily ;;
    description: "Returns TRUE is the organization has generated SaaS or Service revenues above 0 dollars in a given day"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
