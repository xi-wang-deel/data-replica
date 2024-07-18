view: fact_organization_product_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_core.fact_organization_product_monthly
   -- if prod -- analytics.dbt_core.fact_organization_product_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:06/14/24;;
## Updated date:06/14/24;;
# ## Description:'

#       Data Owner: Data Platform Team

#       DEV Owner: None

#       Model Description:

#       We have prepared a model at the granularity of month, organization, business unit, and primary product code. This modeling will aggregate many different data objects onto a single granularity for end-user consumption via our Looker Platform.

#       This model contains information pertaining to various domains, Contracts, CSAT, Invoices, HR, Revenue, etc. in the goal to define a SSOT to be used across the Data Platform.

#       You can find the logic for how we attribute dates and other key dimensions, like business units, to our KPI metrics in the document below:
#       https://docs.google.com/spreadsheets/d/1F6MkSszMy4if4JWB6m_X48_eNyOF6ksB5hZm2jG4zq8/edit#gid=1502819086

#       Notes:
#       - We utilize incremental modeling to fetch records from the intermediate layer. This means that we update the current and last completed month on each run. On Wednesdays and Sundays, we execute a full-refresh on the Core analytics tables.
#       - Some metrics are non-additive meaning that they are calculated at a specific granularity. Example being contracts_active_monthly. For each Core aggregation, we will redefine these metrics at their specific grain.

# ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      organization_id,
      reporting_month,
      business_unit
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
    description: "Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code."
  }

  dimension: organization_month_key {
    hidden: yes
    label: "Organization Month Key"
    type: string
    sql: ${TABLE}.organization_month_key ;;
    description: "Unique id for an organization and month combination. "
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    convert_tz: no
    datatype: date
    description: "Month that the activity happened for a given organization"
    sql: ${TABLE}."REPORTING_MONTH" ;;
  }

  dimension: organization_id {
    label: "Organization ID"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: account_id {
    hidden: yes
    type: string
    label: "Account ID"
    sql: ${TABLE}.account_id ;;
    description: "ID of the Account, mapping to Salesforce Accounts"
  }

  dimension: account_owner_id {
    hidden: yes
    label: "Account Owner ID"
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: "User ID of the account owner, mapping to Salesforce Users"
  }

  dimension: business_unit {
    label: "Business Unit"
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "This field is under TESTING - Field to categorize data by different business categories within Deel        "
  }

  dimension: primary_product_code {
    label: "Primary Product Code"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "This field is under TESTING - Field to categorize data by different product types within different Business Unit categories within Deel          "
  }

  dimension: region {
    label: "Region"
    type: string
    sql: ${TABLE}.region ;;
    description: "The region (region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: sub_region {
    label: "Sub Region"
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "The sub_region (sub_region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: segment {
    label: "Segment"
    type: string
    sql: ${TABLE}.segment ;;
    description: "The segment (segment_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: contracts_active_monthly {
    hidden: yes
    label: "Contracts Active Monthly"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_monthly ;;
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  dimension: contracts_new {
    hidden: yes
    label: "Contracts New"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_new ;;
    description: "Distinct count of new contracts (activated) for an organization in a given time period."
  }

  dimension: contracts_ended {
    hidden: yes
    label: "Contracts Ended"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_ended ;;
    description: "Number of contracts that ended (is_last_day_of_work = true) for an organization in given time period.                    "
  }

  dimension: terminations_executed {
    hidden: yes
    label: "Terminations Executed"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_executed ;;
    description: "Number of terminations executed by an organization in given time period. This is captured across all contacts types."
  }

  dimension: terminations_addressable_executed {
    hidden: yes
    label: "Terminations Addressable Executed"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_addressable_executed ;;
    description: "Number of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type."
  }

  dimension: engage_plugins_active_monthly {
    hidden: yes
    label: "Engage Plugins Active Monthly"
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.engage_plugins_active_monthly ;;
    description: "Total number of plugins with a status = active in a given month"
  }

  dimension: zd_tickets_created {
    hidden: yes
    label: "Zd Tickets Created"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.zd_tickets_created ;;
    description: "Number of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status."
  }

  dimension: zd_tickets_first_escalated {
    hidden: yes
    label: "Zd Tickets Escalated"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.zd_tickets_first_escalated ;;
    description: "Number of Zendesk tickets escalated to the first assigned escalation agent in a given time range"
  }

  dimension: csat_reviews_submitted {
    hidden: yes
    label: "Csat Reviews Submitted"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted ;;
    description: "Total number of CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_good {
    hidden: yes
    label: "Csat Reviews Submitted Good"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_good ;;
    description: "Number of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_bad {
    hidden: yes
    label: "Csat Reviews Submitted Bad"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_bad ;;
    description: "Number of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_neutral {
    hidden: yes
    label: "Csat Reviews Submitted Neutral"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_neutral ;;
    description: "Number of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: contracts_payable {
    hidden: yes
    type: number
    label: "Contracts Payable"
    group_label: "Contract Dimensions"
    sql: ${TABLE}.contracts_payable ;;
    description: "Total number of contracts with paid/issued invoices in a given month paid by the organization"
  }

  dimension: has_contracts_payable_monthly {
    hidden: yes
    type: yesno
    group_label: "Organization Booleans"
    sql: ${TABLE}.has_contracts_payable_monthly ;;
    description: "Returns TRUE for organizations that have at least one contract with an issued/payable invoice in a given month."
  }

  dimension: is_organization_payable_monthly {
    hidden: yes
    label: "Is Organization Payable Monthly"
    group_label: "Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_organization_payable_monthly ;;
    description: "Returns TRUE for organizations that have at least one issued invoice in a given month. Exclusively invoices with a status of processing / paid, excluding credit notes, refunds, and deposits."
  }

  dimension: invoices_issued {
    hidden: yes
    type: number
    label: "Invoices Issued"
    sql: ${TABLE}.invoices_issued ;;
    group_label: "Payment Dimensions"
    description: "Total number of invoices issued for an organization in a given month"
  }

  dimension: invoice_issued_amount_usd {
    hidden: yes
    type: number
    label: "Invoices Issued Amount USD"
    sql: ${TABLE}.invoice_issued_amount_usd ;;
    group_label: "Payment Dimensions"
    description: "Invoice [$] amount issued for an organization in a given month"
  }

  dimension: gmv_amount_usd {
    hidden: yes
    label: "Gmv Amount USD"
    group_label: "GMV Dimensions"
    type: number
    sql: ${TABLE}.gmv_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices"
  }

  dimension: gmv_paid_amount_usd {
    hidden: yes
    label: "Gmv Paid Amount USD"
    group_label: "GMV Dimensions"
    type: number
    sql: ${TABLE}.gmv_paid_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to paid invoices"
  }

  dimension: gmv_processing_amount_usd {
    hidden: yes
    label: "Gmv Processing Amount USD"
    group_label: "GMV Dimensions"
    type: number
    sql: ${TABLE}.gmv_processing_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to processing invoices"
  }

  dimension: gmv_pending_amount_usd {
    hidden: yes
    label: "Gmv Pending Amount USD"
    group_label: "GMV Dimensions"
    type: number
    sql: ${TABLE}.gmv_pending_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to pending invoices"
  }

  dimension: gmv_open_amount_usd {
    hidden: yes
    label: "Gmv Open Amount USD"
    group_label: "GMV Dimensions"
    type: number
    sql: ${TABLE}.gmv_open_amount_usd ;;
    description: "Total amount of Gross Merchandise Value tied to open invoices"
  }

  dimension: contracts_generating_revenue {
    hidden: yes
    label: "Contracts Generating Revenue"
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.contracts_generating_revenue ;;
    description: "Number of contracts that have revenue attributed in given time period. This accounts for revenue from ALL streams."
  }

  dimension: saas_revenue_usd {
    hidden: yes
    label: "SaaS Revenue USD"
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.saas_revenue_usd ;;
    description: "Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
  }

  dimension: service_revenue_usd {
    hidden: yes
    label: "Service Revenue USD"
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.service_revenue_usd ;;
    description: "Total amount of Service revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'Services'."
  }

  dimension: revenue_usd {
    hidden: yes
    label: "Revenue USD"
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.revenue_usd ;;
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
  }

  dimension: arr_usd {
    hidden: yes
    label: "ARR USD"
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.arr_usd ;;
    description: "Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
  }

  dimension: is_organization_generating_revenue_monthly {
    hidden: yes
    label: "Is Organization Generating Revenue Monthly"
    group_label: "Revenue Dimensions"
    type: yesno
    sql: ${TABLE}.is_organization_generating_revenue_monthly ;;
    description: "Returns TRUE if an organization had at least one contract contributing revenue in a given month"
  }

  dimension: is_organization_generating_saas_service_revenue_monthly {
    hidden: yes
    label: "Is Organization Generating Saas Service Revenue Monthly"
    group_label: "Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_organization_generating_saas_service_revenue_monthly ;;
    description: "Returns TRUE is the organization has generated SaaS or Service revenues above 0 dollars in a given month      "
  }

  dimension: is_organization_active_monthly {
    hidden: yes
    label: "Is Organization Active Monthly"
    group_label: "Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_organization_active_monthly ;;
    description: "Returns TRUE if an organization had either saas_revenue, service_revenue, or contracts_active above 0 in a given month"
  }

  dimension: is_organization_new {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_organization_new ;;
    description: ""
  }

  dimension: saas_revenue_usd_0m {
    hidden: yes
    type: string
    sql: ${TABLE}.saas_revenue_usd_0m ;;
    description: "SaaS revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  dimension: saas_revenue_usd_12m {
    hidden: yes
    type: string
    sql: ${TABLE}.saas_revenue_usd_12m ;;
    description: "SaaS revenue 12 months before the reporting month."
  }

  dimension: revenue_usd_0m {
    hidden: yes
    type: string
    sql: ${TABLE}.revenue_usd_0m ;;
    description: "All revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  dimension: revenue_usd_12m {
    hidden: yes
    type: string
    sql: ${TABLE}.revenue_usd_12m ;;
    description: "All revenue 12 months before the reporting month."
  }

  dimension: products_active_start_of_month {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_start_of_month ;;
    description: ""
  }

  dimension: products_churning_end_of_month {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churning_end_of_month ;;
    description: ""
  }

  dimension: products_active_12m {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_12m ;;
    description: ""
  }

  dimension: products_churned_end_of_month_after_active_12m {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m ;;
    description: ""
  }

  dimension: products_churned_in_next_12m {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_in_next_12m ;;
    description: ""
  }

  dimension: products_won_back_in_next_12m {
    hidden: yes
    type: number
    sql: ${TABLE}.products_won_back_in_next_12m ;;
    description: ""
  }

  dimension: products_churning_end_of_month_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churning_end_of_month_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_active_start_of_month_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_start_of_month_orgs_above_500_usd ;;
    description: "The number of products which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_churned_end_of_month_after_active_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m_orgs_above_500_usd ;;
    description: "The number of products lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_active_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_12m_orgs_above_500_usd ;;
    description: "The number of products which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_churned_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_won_back_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.products_won_back_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: opportunities_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_closed_won ;;
    description: ""
  }

  dimension: opportunities_closed_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_closed ;;
    description: ""
  }

  dimension: expected_mrr_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_closed_won_closed_won ;;
    description: ""
  }

  dimension: line_item_quantity_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_closed_won ;;
    description: ""
  }

  dimension: opportunities_new_business_closed_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_closed ;;
    description: ""
  }

  dimension: opportunities_new_business_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_closed_won ;;
    description: ""
  }

  dimension: expected_mrr_new_business_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_new_business_closed_won ;;
    description: ""
  }

  dimension: line_item_quantity_new_business_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_new_business_closed_won ;;
    description: ""
  }

  dimension: opportunities_expansion_closed_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_closed ;;
    description: ""
  }

  dimension: opportunities_expansion_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_closed_won ;;
    description: ""
  }

  dimension: expected_mrr_expansion_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_expansion_closed_won ;;
    description: ""
  }

  dimension: line_item_quantity_expansion_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_expansion_closed_won ;;
    description: ""
  }

  dimension: opportunities_cross_sell_closed_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_closed ;;
    description: ""
  }

  dimension: opportunities_cross_sell_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_closed_won ;;
    description: ""
  }

  dimension: expected_mrr_cross_sell_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_cross_sell_closed_won ;;
    description: ""
  }

  dimension: line_item_quantity_cross_sell_closed_won_non_additive {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_cross_sell_closed_won ;;
    description: ""
  }

#}


##################
#----MEASURES----#
##################

#{

  measure: count_rows {
    hidden: yes
    type: count
    drill_fields: [detail*]
    description: "Number of rows in the source table"
  }

#}

}
