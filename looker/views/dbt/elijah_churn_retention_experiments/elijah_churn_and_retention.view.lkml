view: elijah_churn_and_retention {
  view_label: "Elijah's Test C&R View"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_success.churn_and_retention
    -- if prod -- analytics.dbt_success.churn_and_retention
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:10/20/23;;
## Updated date:10/20/23;;
## Description:"Data Owner: Trevor Pahigian, Revenue & Growth\n\nSlack Channel ID: C05B2CB4THD\n      \nThis is the production/analytics version of the Churn Model, which is utilized in the Looker Churn and Return explore. \n\nThis model is designed to compare month over month activity to output a churn labeling system for both the contract and organization level. This model will only account for SaaS revenues where a contract_id is present. A row in this table represent a contract per organization per month.\n\n### Context\n\nWe have introduced a new version of the churn model that now measures our changes in revenue data at the contract level. This lower granularity is key in deriving activity based metric at the organization level. Note that the revenue included in the churn model needs to be SaaS related and attributed at the contract level.\n\nUsing this new source will grant the ability to drill into an organization's activity to see what contracts are contributing to specific activity. For example, with this source you can see if a specific type of contract is causing a majority of churn at an organization. In addition, you could use fields like contract completed date to see if changes in revenue are caused by terminations or natural contract ends.\n\n### Procedure\n\n* Step 1 - Query revenue source\n  * Query for revenue data per contract from revenue table. \n  * Filter for only SaaS streams. \n  * Group revenue data by month. \n* Step 2 - Transformations and labeling \n  * Use monthly revenue comparison to categorize **Contract Activity.**\n  * Aggregate contract activity, and use monthly comparison to categorize **Organization Activity.**\n* Step 3 - Join to related data sources \n  * Merge the churn data set to external sources for more data points. \n  * Join to contract metadata, vitally churn tracking, and contract termination details.\n* Step 4 - Surface for Looker\n  * Surface the analytics layer data mart to be queried in Snowflake and used for outbound analytics like Looker.\n\n### Notes\nSee below for column descriptions around *activity_type* labels - we measure at both the contract and organization level. In the field descriptions below, we provide a table format describing each label.";;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key representing a contract per organization per month."
  }

  dimension: org_key  {
    type: string
    hidden: yes
    sql: ${analysed_month_month} || ${organization_id}  ;;
  }


  dimension_group: org_first_month {
    group_label: "Organization Dimensions"
    description: "Date for organization first revenue record."
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.org_first_month ;;
  }

  dimension_group: prev_org_churn_month {
    group_label: "Organization Dimensions"
    description: "If previous record for organization was a churn event, this field will populate that date on the current record."
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.prev_org_churn_month ;;
  }

  dimension_group: analysed_month {
    type: time
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.analysed_month ;;
  }

  dimension: is_excluding_last_3_months{
    group_label: "Date Dimensions"
    description: "Filter by Yes to remove the latest 3 completed months from the window."
    type: yesno
    sql: ${TABLE}.analyzed_month < DATE_TRUNC('month', GETDATE()) - interval '3 month' ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID from Deel platform."
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract OID from Deel platform."
  }

  dimension: contract_activity_type {
    type: string
    sql: ${TABLE}.contract_activity_type ;;
    description: "Contract churn activity label, derived from revenue changes month over month.

| Activity Type     | Description                                                         |
|-------------------|---------------------------------------------------------------------|
| new               | first month that both, contract and organization record revenue     |
| upsell            | an existing organization has a new contract                         |
| price up          | positive revenue change when compared to previous month             |
| flat              | either local or US based revenue is equal to previous month         |
| price down        | negative revenue change when compared to previous month             |
| at risk           | no revenue records* recorded for a first consecutive month          |
| no payment        | no revenue records* recorded for a second consecutive month         |
| return price up   | positive revenue change after contract labeled at risk              |
| return flat       | either local or US based revenue is equal to previous at risk month |
| return price down | negative revenue change after contract labeled at risk              |
| saved price up    | positive revenue change after contract labeled no payment           |
| saved flat        | US revenue is equal after contract labeled at risk                  |
| saved price down  | negative revenue change after contract labeled no payment           |
* no revenue records means that we have a lack of any records. If a contract records with [$]0 then we treat this as a realized record."
  }

  dimension: is_contract_churn_final {
    type: yesno
    sql: ${TABLE}.is_contract_churn_final ;;
    description: "True when churn event is latest activity from contract, meaning the contract did not return to generate revenue."
  }

  dimension: organization_activity_type {
    type: string
    sql: ${TABLE}.organization_activity_type ;;
    description: "Org churn activity label, derived from revenue and contract changes month over month.

| Activity Type      | Description                                                         |
|--------------------|---------------------------------------------------------------------|
| new                | organizations’ first month with revenue records                     |
| growth             | realized MRR is higher than the expected MRR (excluding flat MRR*)  |
| flat               | realized MRR is within +/-1 from expected MRR (excluding flat MRR*) |
| contraction        | realized MRR is less than the expected MRR (excluding flat MRR)     |
| at risk            | no contracts generated revenue and at least 1 is at risk            |
| return after risk  | an organization generates revenue after an at risk event            |
| churn              | no contracts generated revenue and all contracts show no payment    |
| return after churn | an organization generates new revenue after a churn event           |
* flat_MRR represents the change in revenue that occurs when either US or local revenue is equal to the month before. The assumption is that this revenue change in USD will be equal to the change caused from FX changes."
  }

  dimension: is_org_churn_final {
    type: yesno
    sql: ${TABLE}.is_org_churn_final ;;
    description: "True when churn event is latest activity from organization, meaning the organization did not return to generate revenue."
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: ""
  }

  dimension: contract_type_group {
    type: string
    sql: ${TABLE}.contract_type_group ;;
    description: ""
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: ""
  }

  dimension: is_contract_free {
    type: yesno
    sql: ${TABLE}.is_contract_free ;;
    description: "True if previous record from contract displayed revenue record with [$]0 dollars."
  }

  dimension: is_discount_end {
    type: yesno
    sql: ${TABLE}.is_discount_end ;;
    description: "True when the previous month had [$]0, but now the contract has revenue over [$]0."
  }

  dimension: contract_first_month {
    type: date
    sql: ${TABLE}.contract_first_month ;;
    description: "First month where the contracts had SaaS revenue records."
  }

  dimension: is_contract_first_month {
    type: yesno
    sql: ${TABLE}.is_contract_first_month ;;
    description: "True when analysed month is equal to the contracts first month."
  }

  dimension_group: contract_completed {
    type: time
    timeframes: [
      date

    ]
    sql: ${TABLE}.contract_completed_at ;;
    description: ""
  }

  dimension: is_contract_completed_month {
    type: yesno
    sql: ${TABLE}.is_contract_completed_month ;;
    description: ""
  }

  dimension: is_contract_completed {
    type: yesno
    sql: ${TABLE}.is_contract_completed ;;
    description: ""
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}.contract_status ;;
    description: ""
  }

  dimension: contract_end_type {
    type: string
    sql: ${TABLE}.contract_end_type ;;
    description: ""
  }

  dimension: contract_end_reason {
    type: string
    sql: ${TABLE}.contract_end_reason ;;
    description: ""
  }

  dimension: is_contract_saved {
    type: yesno
    sql: ${TABLE}.is_contract_saved ;;
    description: "True when the contract is returning after a churn (no payment) event."
  }

  dimension: was_migrated_to_gp {
    type: yesno
    sql: ${TABLE}.was_migrated_to_gp ;;
    description: "Flag indicating if EOR contracts was migrated to Global Payroll"
  }

  dimension: has_work_visa_contract {
    type: yesno
    sql: ${TABLE}.has_work_visa_contract ;;
    description: ""
  }

  dimension: has_benefits {
    type: yesno
    sql: ${TABLE}.has_benefits ;;
    description: ""
  }

  dimension: has_shield {
    type: yesno
    sql: ${TABLE}.has_shield ;;
    description: ""
  }

  dimension: has_hofy {
    type: yesno
    sql: ${TABLE}.has_hofy ;;
    description: ""
  }

  dimension: has_we_work {
    type: yesno
    sql: ${TABLE}.has_we_work ;;
    description: ""
  }

  dimension: has_nda {
    type: yesno
    sql: ${TABLE}.has_nda ;;
    description: ""
  }

  dimension: has_background_check {
    type: yesno
    sql: ${TABLE}.has_background_check ;;
    description: ""
  }

  dimension: has_contract_add_on {
    type: yesno
    sql: ${TABLE}.has_contract_add_on ;;
    description: ""
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID from Deel platform."
  }

  dimension: is_org_integrated {
    type: yesno
    sql: ${TABLE}.is_org_integrated ;;
    description: ""
  }

  dimension: is_org_jira_client_escalated {
    type: yesno
    sql: ${TABLE}.is_org_jira_client_escalated ;;
    description: "Returns TRUE if an Organization has a Client Escalation ticket created in JIRA during the given month. Utilzing only Issue Types in ('Scale Client Escalations', 'Client Escalation').           "
  }

  dimension: is_org_vitally_churn_noted {
    type: yesno
    sql: ${TABLE}.is_org_vitally_churn_noted ;;
    description: "Returns True if the given organization has a vitally Churned Client note created in the given month."
  }

  dimension: is_org_wework {
    type: yesno
    sql: ${TABLE}.is_org_wework ;;
    description: "Boolean to mark whether the organization had at least 1 active wework pass at a given point in time."
  }

  dimension: is_org_hofy {
    type: yesno
    sql: ${TABLE}.is_org_hofy ;;
    description: "Boolean to mark whether the organization had at least 1 active hofy equipment at a given point in time."
  }

  dimension: is_org_provided {
    type: yesno
    sql: ${TABLE}.is_org_provided ;;
    description: "Boolean to mark whether the organization had at least 1 active provided equipment at a given point in time. Non-hofy equipment given by the client externally."
  }

  dimension: is_org_nda {
    type: yesno
    sql: ${TABLE}.is_org_nda ;;
    description: "Boolean to mark whether the organization had at least 1 active nda at a given point in time."
  }

  dimension: is_org_dpa {
    type: yesno
    sql: ${TABLE}.is_org_dpa ;;
    description: "Boolean to mark whether the organization had at least 1 active dpa at a given point in time."
  }

  dimension: is_org_shield {
    type: yesno
    sql: ${TABLE}.is_org_shield ;;
    description: "Boolean to mark whether the organization had at least 1 active shield contract at a given point in time."
  }

  dimension: org_integration_types {
    type: string
    sql: ${TABLE}.org_integration_types ;;
    description: ""
  }

  dimension: has_onboarding_assignment {
    type: yesno
    sql: ${TABLE}.has_onboarding_assignment ;;
    description: "Returns TRUE if assigned sf_csm_id value belongs to a salesforce user with sub_department_c equal to 'Onboarding'. The process dependency is that an organization assigned to an OBM is still in Onboarding, or no longer managed."
  }

  dimension: org_first_month {
    type: date
    sql: ${TABLE}.org_first_month ;;
    description: "First month where the organization had SaaS revenue records."
  }

  dimension: is_org_first_month {
    type: yesno
    sql: ${TABLE}.is_org_first_month ;;
    description: "True when analysed month is equal to the organizations first month."
  }

  dimension: prev_org_churn_month {
    type: date
    sql: ${TABLE}.prev_org_churn_month ;;
    description: "Previous month value in the case of returning after churn."
  }

  dimension: churned_reason {
    type: string
    sql: ${TABLE}.churned_reason ;;
    description: ""
  }

  dimension: churned_sub_reason {
    type: string
    sql: ${TABLE}.churned_sub_reason ;;
    description: ""
  }

  dimension: churned_addressable {
    type: string
    sql: ${TABLE}.churned_addressable ;;
    description: ""
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}.revenue_stream ;;
    description: "List aggregation of revenue streams recorded for a contract in a given month."
  }

  dimension: local_currency {
    type: string
    sql: ${TABLE}.local_currency ;;
    description: "List aggregation of local currencies recorded for a contract in a given month."
  }

  dimension: contracts_expected {
    type: number
    sql: ${TABLE}.contracts_expected ;;
    description: "Number of contracts that were present at the end of he previous month, and expected in the current month. This includes at risk contracts from the previous month."
  }

  dimension: contracts_new {
    type: number
    sql: ${TABLE}.contracts_new ;;
    description: "Number of contracts created in an orgs first month, or contracts returning after a churn (no payment) event."
  }

  dimension: contracts_upsell {
    type: number
    sql: ${TABLE}.contracts_upsell ;;
    description: "Number of contracts created by an existing organization."
  }

  dimension: contracts_price_up {
    type: number
    sql: ${TABLE}.contracts_price_up ;;
    description: "Number of contracts that displayed a positive change in revenue when compared to the previous month."
  }

  dimension: contracts_flat {
    type: number
    sql: ${TABLE}.contracts_flat ;;
    description: "Number of contracts that had no revenue change when comparing local or US revenues."
  }

  dimension: contracts_price_down {
    type: number
    sql: ${TABLE}.contracts_price_down ;;
    description: "Number of contracts that displayed a negative change in revenue when compared to the previous month."
  }

  dimension: contracts_at_risk {
    type: number
    sql: ${TABLE}.contracts_at_risk ;;
    description: "Number of contracts that displayed no revenue records for a single consecutive month."
  }

  dimension: contracts_no_payment {
    type: number
    sql: ${TABLE}.contracts_no_payment ;;
    description: "Number of contracts that displayed no revenue records for a second consecutive month."
  }

  dimension: contracts_realized {
    type: number
    sql: ${TABLE}.contracts_realized ;;
    description: "Number of contracts that were not churned or at risk."
  }

  dimension: contracts_retained {
    type: number
    sql: ${TABLE}.contracts_retained ;;
    description: "Number of contracts present at the beginning of a month and not churned."
  }

  dimension: mrr_expected {
    type: string
    sql: ${TABLE}.mrr_expected ;;
    description: "SaaS revenue that is present at end of the previous month. This includes at risk MRR from the previous month."
  }

  dimension: mrr_new {
    type: string
    sql: ${TABLE}.mrr_new ;;
    description: "SaaS revenue collected during an organizations first month, or contracts returning after a churn event."
  }

  dimension: mrr_upsell {
    type: string
    sql: ${TABLE}.mrr_upsell ;;
    description: "SaaS revenue changes derived from contracts created at existing organizations."
  }

  dimension: mrr_price_up {
    type: string
    sql: ${TABLE}.mrr_price_up ;;
    description: "SaaS revenue changes from contracts that experienced a positive change when compared to the previous month."
  }

  dimension: mrr_flat {
    type: string
    sql: ${TABLE}.mrr_flat ;;
    description: "SaaS revenue changes from flat contracts. This represents the FX changes when local or US payment remains constant."
  }

  dimension: mrr_price_down {
    type: string
    sql: ${TABLE}.mrr_price_down ;;
    description: "SaaS revenue changes from contracts that experienced a negative change when compared to the previous month."
  }

  dimension: mrr_at_risk {
    type: string
    sql: ${TABLE}.mrr_at_risk ;;
    description: "SaaS revenue possible loss from contracts with no revenue records for a single consecutive month."
  }

  dimension: mrr_no_payment {
    type: string
    sql: ${TABLE}.mrr_no_payment ;;
    description: "SaaS revenue loss from contracts with no revenue records for a second consecutive month."
  }

  dimension: mrr_retained {
    type: string
    sql: ${TABLE}.mrr_retained ;;
    description: "SaaS revenue present at the beginning of a month and not churned."
  }

  dimension: mrr_realized {
    type: string
    sql: ${TABLE}.mrr_realized ;;
    description: "SaaS revenues in a month that were not churned or at risk."
  }

  dimension: mrr_diff {
    type: string
    sql: ${TABLE}.mrr_diff ;;
    description: "The change between expected and realized MRR in a given month."
  }

  dimension: orgs_expected {
    type: number
    sql: ${TABLE}.orgs_expected ;;
    description: "The number of organization present in the last period, and expected in the current period. This includes at risk organizations from the previous period."
  }

  dimension: orgs_new {
    type: number
    sql: ${TABLE}.orgs_new ;;
    description: "Number of organizations entering the churn model in their first month, or returning after a churn event."
  }

  dimension: orgs_growth {
    type: number
    sql: ${TABLE}.orgs_growth ;;
    description: "Number of organizations with realized MRR higher than the expected MRR."
  }

  dimension: orgs_flat {
    type: number
    sql: ${TABLE}.orgs_flat ;;
    description: "Number of organizations with realized MRR equal to the expected MRR. Removing flat (FX) changes from the comparison."
  }

  dimension: orgs_contraction {
    type: number
    sql: ${TABLE}.orgs_contraction ;;
    description: "Number of organizations with realized MRR lower than the expected MRR."
  }

  dimension: orgs_at_risk {
    type: number
    sql: ${TABLE}.orgs_at_risk ;;
    description: "Number of organization that had no contracts record SaaS revenue for a single month."
  }

  dimension: orgs_return {
    type: number
    sql: ${TABLE}.orgs_return ;;
    description: "Number of organization that returned after an at risk event."
  }

  dimension: orgs_churned {
    type: number
    sql: ${TABLE}.orgs_churned ;;
    description: "Number of organization that had no contracts record SaaS revenue for a second consecutive month."
  }

  dimension: orgs_retained {
    type: number
    sql: ${TABLE}.orgs_retained ;;
    description: "Number of organizations that were present at the end of the previous period, and not churned during the current month."
  }

  dimension: orgs_active {
    type: number
    sql: ${TABLE}.orgs_active ;;
    description: "Number of organizations that were present during a given month, an not at risk or churned."
  }

  dimension: is_org_new {
    type: yesno
    hidden: yes
    sql: ${organization_activity_type} in ('new', 'return after churn');;
  }

  dimension: is_contract_new{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('new', 'saved flat', 'saved price up', 'saved price down');;
  }

  dimension: is_contract_flat{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('flat', 'return flat');;
  }

  dimension: is_contract_price_down{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('price down', 'return price down');;
  }

  dimension: is_contract_price_up{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('price up', 'return price up');;
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }



#}

}
