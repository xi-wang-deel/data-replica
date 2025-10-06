view: fact_organization_product_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_organization_product_monthly
   -- if prod -- analytics.core.fact_organization_product_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:06/14/24;;
## Updated date:08/01/24;;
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
    sql: ${TABLE}.reporting_month ;;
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

  dimension: contracts_active_monthly_dim {
    hidden: yes
    label: "Contracts Active Monthly"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_monthly ;;
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  dimension: contracts_active_eom_dim {
    hidden: yes
    label: "Contracts Active EOM"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active_eom ;;
    description: "Distinct count of contracts active for an organization at the end of a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  dimension: contracts_new_dim {
    hidden: yes
    label: "Contracts New"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_new ;;
    description: "Distinct count of new contracts (activated) for an organization in a given time period."
  }

  dimension: contracts_ended_dim {
    hidden: yes
    label: "Contracts Ended"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_ended ;;
    description: "Number of contracts that ended (is_contract_ended = true) for an organization in given time period.                    "
  }

  dimension: terminations_executed_dim {
    hidden: yes
    label: "Terminations Executed"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_executed ;;
    description: "Number of terminations executed by an organization in given time period. This is captured across all contacts types."
  }

  dimension: terminations_addressable_executed_dim {
    hidden: yes
    label: "Terminations Addressable Executed"
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.terminations_addressable_executed ;;
    description: "Number of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type."
  }

  dimension: engage_plugins_active_monthly_dim {
    hidden: yes
    label: "Engage Plugins Active Monthly"
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.engage_plugins_active_monthly ;;
    description: "Total number of plugins with a status = active in a given month"
  }

  dimension: zd_tickets_created_dim {
    hidden: yes
    label: "Zd Tickets Created"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.zd_tickets_created ;;
    description: "Number of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status."
  }

  dimension: zd_tickets_first_escalated_dim {
    hidden: yes
    label: "Zd Tickets Escalated"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.zd_tickets_first_escalated ;;
    description: "Number of Zendesk tickets escalated to the first assigned escalation agent in a given time range"
  }

  dimension: csat_reviews_submitted_dim {
    hidden: yes
    label: "Csat Reviews Submitted"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted ;;
    description: "Total number of CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_good_dim {
    hidden: yes
    label: "Csat Reviews Submitted Good"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_good ;;
    description: "Number of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_bad_dim {
    hidden: yes
    label: "Csat Reviews Submitted Bad"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_bad ;;
    description: "Number of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: csat_reviews_submitted_neutral_dim {
    hidden: yes
    label: "Csat Reviews Submitted Neutral"
    group_label: "Engagement Dimensions"
    type: number
    sql: ${TABLE}.csat_reviews_submitted_neutral ;;
    description: "Number of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  dimension: contracts_payable_dim {
    hidden: yes
    type: number
    label: "Contracts Payable"
    group_label: "Contract Dimensions"
    sql: ${TABLE}.contracts_payable ;;
    description: "Total number of contracts with paid/issued invoices in a given month paid by the organization"
  }

  dimension: contracts_payable_new_dim {
    hidden: yes
    type: number
    label: "New Contracts Payable"
    group_label: "Contract Dimensions"
    sql: ${TABLE}.contracts_payable_new ;;
    description: "Total number of contracts with paid/issued invoices for the first time EVER, in a given month paid by the organization "
  }

  dimension: contracts_payable_activated_dim {
    hidden: yes
    type: number
    label: "Activated Contracts Payable"
    group_label: "Contract Dimensions"
    sql: ${TABLE}.contracts_payable_activated ;;
    description: "Total number of contracts that became payable in a given month, but weren't payable in the previous month"
  }

  dimension: contracts_payable_deactivated_dim {
    hidden: yes
    type: number
    label: "Deactivated Contracts Payable"
    group_label: "Contract Dimensions"
    sql: ${TABLE}.contracts_payable_deactivated ;;
    description: "Total number of contracts that aren't payable in a given month, but were payable in the previous month"
  }

  dimension: has_contracts_payable_monthly {
    hidden: yes
    type: yesno
    group_label: "Organization Booleans"
    sql: ${TABLE}.has_contracts_payable_monthly ;;
    description: "Returns TRUE for organizations that have at least one contract with an issued/payable invoice in a given month."
  }

  dimension: has_contracts_payable_new_monthly {
    hidden: yes
    type: yesno
    group_label: "Organization Booleans"
    sql: ${TABLE}.has_contracts_payable_new_monthly ;;
    description: "Returns TRUE for organizations that have at least one contract with an issued/payable invoice for the first time ever in a given month. "
  }

  dimension: is_organization_payable_monthly {
    hidden: yes
    label: "Is Organization Payable Monthly"
    group_label: "Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_organization_payable_monthly ;;
    description: "Returns TRUE for organizations that have at least one issued invoice in a given month. Exclusively invoices with a status of processing / paid, excluding credit notes, refunds, and deposits."
  }

  dimension: gmv_amount_usd_by_issue_date_dim {
    hidden: yes
    label: "Gmv Amount USD"
    group_label: "GMV by Issue Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices"
  }

  dimension: gmv_paid_amount_usd_by_issue_date_dim {
    hidden: yes
    label: "Gmv Paid Amount USD"
    group_label: "GMV by Issue Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_paid_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid invoices"
  }

  dimension: gmv_processing_amount_usd_by_issue_date_dim {
    hidden: yes
    label: "Gmv Processing Amount USD"
    group_label: "GMV by Issue Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_processing_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to processing invoices"
  }

  dimension: gmv_pending_amount_usd_by_issue_date_dim {
    hidden: yes
    label: "Gmv Pending Amount USD"
    group_label: "GMV by Issue Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_pending_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to pending invoices"
  }

  dimension: gmv_open_amount_usd_by_issue_date_dim {
    hidden: yes
    label: "Gmv Open Amount USD"
    group_label: "GMV by Issue Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_open_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to open invoices"
  }

  dimension: gmv_amount_usd_by_paid_date_dim {
    hidden: yes
    label: "Gmv Amount USD"
    group_label: "GMV by Paid Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_amount_usd_by_paid_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices"
  }

  dimension: gmv_paid_amount_usd_by_paid_date_dim {
    hidden: yes
    label: "Gmv Paid Amount USD"
    group_label: "GMV by Paid Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_paid_amount_usd_by_paid_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid invoices"
  }

  dimension: gmv_processing_amount_usd_by_paid_date_dim {
    hidden: yes
    label: "Gmv Processing Amount USD"
    group_label: "GMV by Paid Date Dimensions"
    type: number
    sql: ${TABLE}.gmv_processing_amount_usd_by_paid_date ;;
    description: "Total amount of Gross Merchandise Value tied to processing invoices"
  }

  dimension: contracts_generating_revenue_dim {
    hidden: yes
    label: "Contracts Generating Revenue"
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.contracts_generating_revenue ;;
    description: "Number of contracts that have revenue attributed in given time period. This accounts for revenue from ALL streams."
  }

  dimension: saas_revenue_usd_dim {
    hidden: yes
    label: "SaaS Revenue USD"
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.saas_revenue_usd ;;
    description: "Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
  }

  dimension: service_revenue_usd_dim {
    hidden: yes
    label: "Service Revenue USD"
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.service_revenue_usd ;;
    description: "Total amount of Service revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'Services'."
  }

  dimension: revenue_usd_dim {
    hidden: yes
    label: "Revenue USD"
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.revenue_usd ;;
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
  }

  dimension: arr_usd_dim {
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
    description: "Based on the Organization Lifecycle Status, whether the Primary Product Revenue is considered New Logo."
  }

  dimension: is_organization_cross_sell {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_organization_cross_sell ;;
    description: "Returns TRUE if an organization was flagged as cross sell in a given month by Organization Lifecycle Status."
  }

  dimension: saas_revenue_usd_0m_dim {
    hidden: yes
    type: string
    sql: ${TABLE}.saas_revenue_usd_0m ;;
    description: "SaaS revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  dimension: saas_revenue_usd_12m_dim {
    hidden: yes
    type: string
    sql: ${TABLE}.saas_revenue_usd_12m ;;
    description: "SaaS revenue 12 months before the reporting month."
  }

  dimension: least_saas_revenue_usd_0m_12m_dim {
    hidden: yes
    type: string
    sql: ${TABLE}.least_saas_revenue_usd_0m_12m ;;
    description: "Least SaaS revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  dimension: revenue_usd_0m_dim {
    hidden: yes
    type: string
    sql: ${TABLE}.revenue_usd_0m ;;
    description: "All revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  dimension: revenue_usd_12m_dim {
    hidden: yes
    type: string
    sql: ${TABLE}.revenue_usd_12m ;;
    description: "All revenue 12 months before the reporting month."
  }

  dimension: least_revenue_usd_0m_12m_dim {
    hidden: yes
    type: string
    sql: ${TABLE}.least_revenue_usd_0m_12m ;;
    description: "Least all revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  dimension: products_active_start_of_month_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_start_of_month ;;
    description: ""
  }

  dimension: products_churning_end_of_month_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churning_end_of_month ;;
    description: ""
  }

  dimension: products_active_12m_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_12m ;;
    description: ""
  }

  dimension: products_churned_end_of_month_after_active_12m_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m ;;
    description: ""
  }

  dimension: products_churned_in_next_12m_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_in_next_12m ;;
    description: ""
  }

  dimension: products_won_back_in_next_12m_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_won_back_in_next_12m ;;
    description: ""
  }

  dimension: products_churning_end_of_month_orgs_above_500_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churning_end_of_month_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_active_start_of_month_orgs_above_500_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_start_of_month_orgs_above_500_usd ;;
    description: "The number of products which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_churned_end_of_month_after_active_12m_orgs_above_500_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m_orgs_above_500_usd ;;
    description: "The number of products lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_active_12m_orgs_above_500_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_active_12m_orgs_above_500_usd ;;
    description: "The number of products which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_churned_in_next_12m_orgs_above_500_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_churned_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: products_won_back_in_next_12m_orgs_above_500_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}.products_won_back_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  dimension: opportunities_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_won ;;
    description: ""
  }

  dimension: opportunities_decided_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_decided ;;
    description: ""
  }

  dimension: month_diff_reporting_month_to_current_month {
    type: number
    hidden: yes
    sql: datediff(month, ${TABLE}."REPORTING_MONTH", date_trunc(month, current_date)) ;;
    description: "This dimension is used to limit retention metrics that have not yet reached the analysis time window, typically 12 months."
  }

  dimension: expected_mrr_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_won ;;
    description: ""
  }

  dimension: line_item_quantity_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_won ;;
    description: ""
  }

  dimension: opportunities_new_logo_decided_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_new_logo_decided ;;
    description: ""
  }

  dimension: opportunities_new_logo_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_new_logo_won ;;
    description: ""
  }

  dimension: expected_mrr_new_logo_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_new_logo_won ;;
    description: ""
  }

  dimension: line_item_quantity_new_logo_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_new_logo_won ;;
    description: ""
  }

  dimension: opportunities_expansion_decided_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_decided ;;
    description: ""
  }

  dimension: opportunities_expansion_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_won ;;
    description: ""
  }

  dimension: expected_mrr_expansion_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_expansion_won ;;
    description: ""
  }

  dimension: line_item_quantity_expansion_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_expansion_won ;;
    description: ""
  }

  dimension: opportunities_cross_sell_decided_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_decided ;;
    description: ""
  }

  dimension: opportunities_cross_sell_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_won ;;
    description: ""
  }

  dimension: expected_mrr_cross_sell_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.expected_mrr_cross_sell_won ;;
    description: ""
  }

  dimension: line_item_quantity_cross_sell_won_non_additive_dim {
    type: number
    hidden: yes
    sql: ${TABLE}.line_item_quantity_cross_sell_won ;;
    description: ""
  }

  dimension: has_equity_integration_active_monthly_dim {
    hidden:  yes
    type: yesno
    sql: ${TABLE}.has_equity_integration_active_monthly ;;
    description: "Shows true if there is any equity integration active in a given month"
    group_label: "Equity info"
  }

  dimension: is_eor_equity_enabled_as_direct_grant_monthly_dim {
    hidden:  yes
    type: yesno
    sql: ${TABLE}.is_eor_equity_enabled_as_direct_grant_monthly ;;
    description: "Shows true if the organization is enabled for eor equity as direct grant on a given month"
    group_label: "Equity info"
  }

  dimension: is_eor_equity_enabled_as_deel_grant_monthly_dim {
    hidden:  yes
    type: yesno
    sql: ${TABLE}.is_eor_equity_enabled_as_deel_grant_monthly ;;
    description: "Shows true if the organization is enabled for eor equity as deel grant on a given month"
    group_label: "Equity info"
  }

  dimension: is_eor_equity_enabled_monthly_dim {
    hidden:  yes
    type: yesno
    sql: ${TABLE}.is_eor_equity_enabled_monthly ;;
    description: "Shows true if the organization is enabled for any eor equity (deel or direct grant) on a given month"
    group_label: "Equity info"
  }


  dimension: has_active_api_usage {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_active_api_usage ;;
    description: "Flags if the organization has active usage of Deel API. This means the organization is directly or indirectly using API or webhook."
    group_label: "Connectivity info"
  }

  dimension: has_active_ai_usage {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_active_ai_usage ;;
    description: "Flags if the organization has a client or worker user with a conversation with Deel AI in the last 30 days."
    group_label: "Connectivity info"
  }

  dimension: count_active_deel_integrations {
    hidden: yes
    type: number
    sql: ${TABLE}.count_active_deel_integrations ;;
    description: "The number of Deel integrations for the organization in a given month."
    group_label: "Connectivity info"
  }

  dimension: count_active_partner_integrations {
    hidden: yes
    type: number
    sql: ${TABLE}.count_active_partner_integrations ;;
    description: "The number of partner integrations for the organization in a given month."
    group_label: "Connectivity info"
  }

  dimension: count_api_requests {
    hidden: yes
    type: number
    sql: ${TABLE}.count_api_requests ;;
    description: "The total number of successful API requests made by the organization in a given month, including direct and indirect use."
    group_label: "Connectivity info"
  }

  dimension: api_gmv_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.api_gmv_usd ;;
    description: "The total transaction value processed by Deel API in USD."
    group_label: "Connectivity info"
    value_format_name: currency_value_format
  }

  dimension: count_webhook_subs {
    hidden: yes
    type: number
    sql: ${TABLE}.count_webhook_subs ;;
    description: "The total number of webhook subscriptions by the organization in a given month, including direct and indirect use."
    group_label: "Connectivity info"
  }

  dimension: count_active_hris_profiles {
    hidden: yes
    type: number
    sql: ${TABLE}.count_active_hris_profiles ;;
    description: "Number of HRIS profiles which had any revenue in the reporting date"
    group_label: "Workers"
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

  measure: contracts_active_monthly {
    label: "Contracts Active Monthly"
    hidden: yes
    type: sum
    sql: ${TABLE}.contracts_active_monthly ;;
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  measure: contracts_active_eom {
    label: "Contracts Active EOM"
    hidden: yes
    type: sum
    sql: ${TABLE}.contracts_active_eom ;;
    description: "Distinct count of contracts active for an organization at the end of a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  measure: contracts_new {
    label: "Contracts New"
    hidden: yes
    type: sum
    sql: ${TABLE}.contracts_new ;;
    description: "Distinct count of new contracts (activated) for an organization in a given time period."
  }

  measure: contracts_ended {
    label: "Contracts Ended"
    hidden: yes
    type: sum
    sql: ${TABLE}.contracts_ended ;;
    description: "Number of contracts that ended (is_contract_ended = true) for an organization in given time period.                    "
  }

  measure: terminations_executed {
    label: "Terminations Executed"
    hidden: yes
    type: sum
    sql: ${TABLE}.terminations_executed ;;
    description: "Number of terminations executed by an organization in given time period. This is captured across all contacts types."
  }

  measure: terminations_addressable_executed {
    label: "Terminations Addressable Executed"
    hidden: yes
    type: sum
    sql: ${TABLE}.terminations_addressable_executed ;;
    description: "Number of addressable terminations executed by an organization in given time period. This is captured across all contract types. Addressable logic is defined per contract type."
  }

  measure: engage_plugins_active_monthly {
    label: "Engage Plugins Active Monthly"
    hidden: yes
    type: sum
    sql: ${TABLE}.engage_plugins_active_monthly ;;
    description: "Total number of plugins with a status = active in a given month"
  }

  measure: zd_tickets_created {
    label: "Zd Tickets Created"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_tickets_created ;;
    description: "Number of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status."
  }

  measure: zd_tickets_reopened_by_end_user {
    label: "Zd Tickets Reopened"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_tickets_reopened_by_end_user ;;
    description: "Number of Zendesk tickets reopened by an enduser for an organization in a given time range."
  }

  measure: zd_tickets_first_escalated {
    label: "Zd Tickets Escalated"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_tickets_first_escalated ;;
    description: "Number of Zendesk tickets escalated to the first assigned escalation agent in a given time range"
  }

  measure: zd_tickets_solved {
    label: "Zd Tickets Solved"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_tickets_solved ;;
    description: "Number of Zendesk tickets solved in a given time frame. This only includes the times they were solved for the final time (ie. not reopened)."
  }

  measure: zd_tickets_first_solved {
    label: "Zd Tickets First Solved"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_tickets_first_solved ;;
    description: "Number of Zendesk tickets first solved in a given time frame. These tickets may have since been reopened."
  }

  measure: zd_csat_total_score {
    label: "Zd CSAT Total Score"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_csat_total_score ;;
    description: "Total CSAT score of all tickets for this organization/product in a given time frame."
  }

  measure: zd_csats {
    label: "Zd CSATs Submitted"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_csats ;;
    description: "Number of ZD CSAT reviews submitted in a given time frame."
  }

  measure: zd_positive_csats {
    label: "Zd Positive CSATs Submitted"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_positive_csats ;;
    description: "Number of positive (score of 4 or 5) ZD CSAT reviews submitted in a given time frame."
  }

  measure: zd_neutral_csats {
    label: "Zd Neutral CSATs Submitted"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_neutral_csats ;;
    description: "Number of neutral (score of 3) ZD CSAT reviews submitted in a given time frame."
  }

  measure: zd_negative_csats {
    label: "Zd Negative CSATs Submitted"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_negative_csats ;;
    description: "Number of negative (score of 1 or 2) ZD CSAT reviews submitted in a given time frame."
  }

  measure: zd_frt_breaches {
    label: "Zd FRT Breaches"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_frt_breaches ;;
    description: "Number of FRT breaches on ZD tickets in a given time frame."
  }

  measure: zd_frt_instances {
    label: "Zd FRT Instances"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_frt_instances ;;
    description: "Number of FRT instances applied to ZD tickets in a given time frame."
  }

  measure: zd_nrt_breaches {
    label: "Zd NRT Breaches"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_nrt_breaches ;;
    description: "Number of NRT breaches on ZD tickets in a given time frame."
  }

  measure: zd_nrt_instances {
    label: "Zd NRT Instances"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_nrt_instances ;;
    description: "Number of NRT instances applied to ZD tickets in a given time frame."
  }

  measure: zd_total_business_seconds_used_to_fulfill_frt {
    label: "Zd FRT Business Seconds"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_total_business_seconds_used_to_fulfill_frt ;;
    description: "Number of seconds used to fulfill FRT SLAs on Zendesk tickets in a given time frame, excluding weekends."
  }

  measure: zd_total_business_seconds_used_to_fulfill_nrt {
    label: "Zd NRT Business Seconds"
    hidden: yes
    type: sum
    sql: ${TABLE}.zd_total_business_seconds_used_to_fulfill_nrt ;;
    description: "Number of seconds used to fulfill NRT SLAs on Zendesk tickets in a given time frame, excluding weekends."
  }

  dimension: is_top_1000_total_cases {
    label: "Top 1000 Orgs by Total Support Cases (12mo)"
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_top_1000_total_cases ;;
    description: "Indicates whether the organization is among the top 1000 with the most total Support Cases created in the last 12 months."
  }

  dimension: is_top_1000_payroll_cases {
    label: "Top 1000 Orgs by Payroll Support Cases (12mo)"
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_top_1000_payroll_cases ;;
    description: "Indicates whether the organization is among the top 1000 with the most Payroll Support Cases created in the last 12 months."
  }

  measure: total_ops_support_cases_created {
    label: "Total Ops Support Cases Created"
    hidden: yes
    type: sum
    sql: ${TABLE}.total_ops_support_cases_created ;;
    description: "Counts the total number of Support Cases created. A Support Case aggregates all linked or escalated Zendesk tickets into a single case, providing an end-to-end view of the customer experience."
  }

  measure: total_ops_support_cases_created_payroll {
    label: "Total Payroll Ops Support Cases Created"
    hidden: yes
    type: sum
    sql: ${TABLE}.total_ops_support_cases_created_payroll ;;
    description: "Counts the total number of Payroll-related Support Cases created. Only includes cases that were ultimately resolved by the Payroll team. Each Support Case consolidates linked or escalated Zendesk tickets into a single view, reflecting the full customer experience."
  }

  measure: csat_reviews_submitted {
    label: "Csat Reviews Submitted"
    hidden: yes
    type: sum
    sql: ${TABLE}.csat_reviews_submitted ;;
    description: "Total number of CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission."
  }

  measure: csat_reviews_submitted_good {
    label: "Csat Reviews Submitted Good"
    hidden: yes
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_good ;;
    description: "Number of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  measure: csat_reviews_submitted_bad {
    label: "Csat Reviews Submitted Bad"
    hidden: yes
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_bad ;;
    description: "Number of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  measure: csat_reviews_submitted_neutral {
    label: "Csat Reviews Submitted Neutral"
    hidden: yes
    type: sum
    sql: ${TABLE}.csat_reviews_submitted_neutral ;;
    description: "Number of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission."
  }

  measure: contracts_payable {
    type: sum
    label: "Contracts Payable"
    hidden: yes
    sql: ${TABLE}.contracts_payable ;;
    description: "Total number of contracts with paid/issued invoices in a given month paid by the organization"
  }

  measure: contracts_payable_new {
    type: sum
    label: "New Contracts Payable"
    hidden: yes
    sql: ${TABLE}.contracts_payable_new ;;
    description: "Total number of contracts with paid/issued invoices for the first time EVER, in a given month paid by the organization "
  }

  measure: contracts_payable_activated {
    type: sum
    label: "Activated Contracts Payable"
    hidden: yes
    group_label: "Contract Dimensions"
    sql: ${TABLE}.contracts_payable_activated ;;
    description: "Total number of contracts that became payable in a given month, but weren't payable in the previous month"
  }

  measure: contracts_payable_deactivated {
    type: sum
    label: "Deactivated Contracts Payable"
    hidden: yes
    group_label: "Contract Dimensions"
    sql: ${TABLE}.contracts_payable_deactivated ;;
    description: "Total number of contracts that aren't payable in a given month, but were payable in the previous month"
  }

  measure: gmv_amount_usd_by_issue_date_m {
    label: "Gmv Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices"
  }

  measure: gmv_paid_amount_usd_by_issue_date_m {
    label: "Gmv Paid Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_paid_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid invoices"
  }

  measure: gmv_processing_amount_usd_by_issue_date_m {
    label: "Gmv Processing Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_processing_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to processing invoices"
  }

  measure: gmv_pending_amount_usd_by_issue_date_m {
    label: "Gmv Pending Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_pending_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to pending invoices"
  }

  measure: gmv_open_amount_usd_by_issue_date_m {
    label: "Gmv Open Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_open_amount_usd_by_issue_date ;;
    description: "Total amount of Gross Merchandise Value tied to open invoices"
  }

  measure: gmv_amount_usd_by_paid_date_m {
    label: "Gmv Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_amount_usd_by_paid_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices"
  }

  measure: gmv_paid_amount_usd_by_paid_date_m {
    label: "Gmv Paid Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_paid_amount_usd_by_paid_date ;;
    description: "Total amount of Gross Merchandise Value tied to paid invoices"
  }

  measure: gmv_processing_amount_usd_by_paid_date_m {
    label: "Gmv Processing Amount USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.gmv_processing_amount_usd_by_paid_date ;;
    description: "Total amount of Gross Merchandise Value tied to processing invoices"
  }

  measure: contracts_generating_revenue_non_additive {
    label: "Contracts Generating Revenue"
    hidden: yes
    type: sum
    sql: ${TABLE}.contracts_generating_revenue ;;
    description: "Number of contracts that have revenue attributed in given time period. This accounts for revenue from ALL streams."
  }

  measure: saas_revenue_usd_m {
    label: "SaaS Revenue USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.saas_revenue_usd ;;
    description: "Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
  }

  measure: saas_revenue_deel_governed_usd_m {
    group_label: "Revenue"
    label: "$ SaaS Revenue - Deel Governed"
    hidden: yes
    type: sum
    sql: ${TABLE}."SAAS_REVENUE_DEEL_GOVERNED_USD" ;;
    description: "Total amount of SaaS revenue for Deel governed revenue streams in USD (e.g. excluding PYSP, PYG). This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
    value_format_name: usd_0
  }

  measure: service_revenue_usd_m {
    label: "Service Revenue USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.service_revenue_usd ;;
    description: "Total amount of Service revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'Services'."
  }

  measure: revenue_usd_m {
    label: "Revenue USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.revenue_usd ;;
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
  }

  measure: arr_usd_m {
    label: "ARR USD"
    hidden: yes
    type: sum
    sql: ${TABLE}.arr_usd ;;
    description: "Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
  }

  measure: new_logo_revenue_usd {
    group_label: "Revenue"
    label: "$ New Logo Revenue"
    type: sum
    sql: ${TABLE}.new_logo_revenue_usd ;;
    description: "All Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue."
    drill_fields: [detail*, new_logo_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: cross_sell_revenue_usd {
    group_label: "Revenue"
    label: "$ Cross-Sell Revenue"
    type: sum
    sql: ${TABLE}.cross_sell_revenue_usd ;;
    description: "All Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."
    drill_fields: [detail*, cross_sell_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: existing_business_revenue_usd {
    group_label: "Revenue"
    label: "$ Existing Business Revenue"
    type: sum
    sql: ${TABLE}.existing_business_revenue_usd ;;
    description: "All Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months."
    drill_fields: [detail*, existing_business_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: existing_business_revenue_usd_mom {
    group_label: "Revenue"
    label: "$ Change Existing Business Revenue - Month-over-Month"
    type: sum
    sql: ${TABLE}.existing_business_revenue_usd_mom ;;
    description: "Month-over-Month change in Existing Business Revenue USD."
    drill_fields: [detail*, existing_business_revenue_usd_mom]
    value_format_name: currency_value_format

  }

  measure: new_logo_saas_revenue_usd {
    group_label: "Revenue"
    label: "$ New Logo SaaS Revenue"
    type: sum
    sql: ${TABLE}.new_logo_saas_revenue_usd ;;
    description: "SaaS Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue."
    drill_fields: [detail*, new_logo_saas_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: cross_sell_saas_revenue_usd {
    group_label: "Revenue"
    label: "$ Cross-Sell SaaS Revenue"
    type: sum
    sql: ${TABLE}.cross_sell_saas_revenue_usd ;;
    description: "SaaS Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."
    drill_fields: [detail*, cross_sell_saas_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: existing_business_saas_revenue_usd {
    group_label: "Revenue"
    label: "$ Existing Business SaaS Revenue"
    type: sum
    sql: ${TABLE}.existing_business_saas_revenue_usd ;;
    description: "SaaS Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months."
    drill_fields: [detail*, existing_business_saas_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: existing_business_saas_revenue_usd_mom {
    group_label: "Revenue"
    label: "$ Change Existing Business SaaS Revenue - Month-over-Month"
    type: sum
    sql: ${TABLE}.existing_business_saas_revenue_usd_mom ;;
    description: "Month-over-Month change in Existing Business SaaS Revenue USD."
    drill_fields: [detail*, existing_business_saas_revenue_usd_mom]
    value_format_name: currency_value_format
  }

  measure: saas_revenue_usd_0m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.saas_revenue_usd_0m ;;
    description: "SaaS revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: saas_revenue_usd_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.saas_revenue_usd_12m ;;
    description: "SaaS revenue 12 months before the reporting month."
  }

  measure: least_saas_revenue_usd_0m_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.least_saas_revenue_usd_0m_12m ;;
    description: "Least SaaS revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: revenue_usd_0m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.revenue_usd_0m ;;
    description: "All revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: revenue_usd_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.revenue_usd_12m ;;
    description: "All revenue 12 months before the reporting month."
  }

  measure: least_revenue_usd_0m_12m_m {
    type: sum
    hidden: yes
    sql: ${TABLE}.least_revenue_usd_0m_12m ;;
    description: "Least all revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: mrr_expanded_yoy_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_yoy ;;
    description: "Expanded MRR, reflecting the growth in SaaS revenue from existing clients/products over the past year."
  }

  measure: mrr_contracted_yoy_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_yoy ;;
    description: "Contracted MRR, indicating a decrease in SaaS revenue from active organizations/products over the past year."
  }

  measure: mrr_churned_yoy_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_yoy ;;
    description: "SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year."
  }

  measure: mrr_new_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_new_mom ;;
    description: "MRR gained from new business, reflecting revenue from new SaaS products compared to the previous month."
  }

  measure: mrr_expanded_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_mom ;;
    description: "MRR expansion among existing customers compared to the previous month."
  }

  measure: mrr_contracted_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_mom ;;
    description: "MRR reduction from current customers compared to the previous month."
  }

  measure: mrr_at_risk_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_at_risk_mom ;;
    description: "MRR flagged as at risk, indicating revenue from products at risk compared to the previous month."
  }

  measure: mrr_returned_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_returned_mom ;;
    description: "MRR returned, reflecting revenue from products that returned to active SaaS this month after previously being at risk."
  }

  measure: mrr_won_back_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_won_back_mom ;;
    description: "MRR regained from won-back products, compared to the previous month."
  }

  measure: mrr_churned_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_mom ;;
    description: "Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year."
  }

  measure: committed_revenue_usd {
    group_label: "Order Forms"
    label: "$ Committed Revenue"
    type: sum
    sql: ${TABLE}.committed_revenue_usd ;;
    description: "Total committed revenue in the month, including both recurring and one-time commitments."
    drill_fields: [detail*, committed_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: committed_recurring_revenue_usd {
    group_label: "Order Forms"
    label: "$ Committed Recurring Revenue"
    type: sum
    sql: ${TABLE}.committed_recurring_revenue_usd ;;
    description: "Total committed revenue in the month, if the product is recurring."
    drill_fields: [detail*, committed_recurring_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: net_realized_recurring_commitment_usd {
    group_label: "Order Forms"
    label: "$ Net Realized Recurring Commitment"
    type: sum
    sql: ${TABLE}.net_realized_recurring_commitment_usd ;;
    description: "For Primary Products that have Committed Recurring Revenue, it is the Recurring Revenue recognized."
    drill_fields: [detail*, net_realized_recurring_commitment_usd]
    value_format_name: currency_value_format
  }

  measure: gross_realized_recurring_commitment_usd {
    group_label: "Order Forms"
    label: "$ Gross Realized Recurring Commitment"
    type: sum
    sql: ${TABLE}.gross_realized_recurring_commitment_usd ;;
    description: "For Primary Products that have Committed Recurring Revenue, it is the Recurring Revenue recognized but capped at Committed Recurring Revenue."
    drill_fields: [detail*, gross_realized_recurring_commitment_usd]
    value_format_name: currency_value_format
  }

  measure: new_commit_tcv {
    group_label: "Order Forms"
    label: "$ New Commit TCV"
    type: sum
    sql: ${TABLE}.new_commit_tcv ;;
    description: "Total Committed Revenue of the Order Form, attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    drill_fields: [detail*, new_commit_tcv]
    value_format_name: currency_value_format
  }

  measure: new_commit_annual_run_rate_usd {
    group_label: "Order Forms"
    label: "$ New Commit Run Rate"
    type: sum
    sql: ${TABLE}.new_commit_annual_run_rate_usd ;;
    description: "Annualized Committed Recurring Revenue based on line items active in the last month of the order form, or annual line items in the last year of the order form. Attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    drill_fields: [detail*, new_commit_annual_run_rate_usd]
    value_format_name: currency_value_format
  }

  measure: new_commit_acv_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.new_commit_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    value_format_name: currency_value_format
  }

  measure: renewal_tcv {
    group_label: "Order Forms"
    label: "$ Renewal TCV"
    type: sum
    sql: ${TABLE}.renewal_tcv ;;
    description: "Total Committed Revenue of the Order Form, attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    drill_fields: [detail*, renewal_tcv]
    value_format_name: currency_value_format
  }

  measure: renewal_annual_run_rate_usd {
    group_label: "Order Forms"
    label: "$ Renewal Run Rate"
    type: sum
    sql: ${TABLE}.renewal_annual_run_rate_usd ;;
    description: "Annualized Committed Recurring Revenue based on line items active in the last month of the order form, or annual line items in the last year of the order form. Attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    drill_fields: [detail*, renewal_annual_run_rate_usd]
    value_format_name: currency_value_format
  }

  measure: renewal_acv_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.renewal_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    value_format_name: currency_value_format
  }

  measure: products_active_start_of_month {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_active_start_of_month ;;
    description: ""
  }

  measure: products_churning_end_of_month {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_churning_end_of_month ;;
    description: ""
  }

  measure: products_active_12m {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_active_12m ;;
    description: ""
  }

  measure: products_churned_end_of_month_after_active_12m {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m ;;
    description: ""
  }

  measure: products_churned_in_next_12m {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_churned_in_next_12m ;;
    description: ""
  }

  measure: products_won_back_in_next_12m {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_won_back_in_next_12m ;;
    description: ""
  }

  measure: products_churning_end_of_month_orgs_above_500_usd {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_churning_end_of_month_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_active_start_of_month_orgs_above_500_usd {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_active_start_of_month_orgs_above_500_usd ;;
    description: "The number of products which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_churned_end_of_month_after_active_12m_orgs_above_500_usd {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m_orgs_above_500_usd ;;
    description: "The number of products lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_active_12m_orgs_above_500_usd {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_active_12m_orgs_above_500_usd ;;
    description: "The number of products which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_churned_in_next_12m_orgs_above_500_usd {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_churned_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_won_back_in_next_12m_orgs_above_500_usd {
    type: sum
    hidden: yes
    sql: ${TABLE}.products_won_back_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: opportunities_won_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_won ;;
    description: ""
  }

  measure: opportunities_decided_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_decided ;;
    description: ""
  }

  measure: expected_mrr_won_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.expected_mrr_won ;;
    description: ""
  }

  measure: line_item_quantity_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.line_item_quantity_won ;;
    description: ""
  }

  measure: opportunities_new_logo_decided_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_logo_decided ;;
    description: ""
  }

  measure: opportunities_new_logo_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_logo_won ;;
    description: ""
  }

  measure: expected_mrr_new_logo_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.expected_mrr_new_logo_won ;;
    description: ""
  }

  measure: line_item_quantity_new_logo_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.line_item_quantity_new_logo_won ;;
    description: ""
  }

  measure: opportunities_expansion_decided_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_decided ;;
    description: ""
  }

  measure: opportunities_expansion_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_won ;;
    description: ""
  }

  measure: expected_mrr_expansion_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.expected_mrr_expansion_won ;;
    description: ""
  }

  measure: line_item_quantity_expansion_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.line_item_quantity_expansion_won ;;
    description: ""
  }

  measure: opportunities_cross_sell_decided_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_decided ;;
    description: ""
  }

  measure: opportunities_cross_sell_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_won ;;
    description: ""
  }

  measure: expected_mrr_cross_sell_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.expected_mrr_cross_sell_won ;;
    description: ""
  }

  measure: line_item_quantity_cross_sell_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.line_item_quantity_cross_sell_won ;;
    description: ""
  }

  measure: active_hris_profiles {
    group_label: "Workers"
    label: "Active HRIS profiles"
    type: sum
    sql: ${TABLE}.count_active_hris_profiles ;;
    description: "The number of active HRIS profiles for the chosen period. Active HRIS Profile is defined as HRIS profile with revenue in the reporting date."
  }

#}

}
