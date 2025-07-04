view: rpt_benefit_referrals {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_salesforce.rpt_benefit_referrals
   -- if prod -- analytics.rpt_salesforce.rpt_benefit_referrals
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:01/19/25;;
## Updated date:01/19/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Identifier for an accunt in Salesforce"
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "Identifier for an opportunity in Salesforce"
  }

  dimension: opportunity_main_poc_contact_id {
    type: string
    sql: ${TABLE}.opportunity_main_poc_contact_id ;;
    description: ""
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}.opportunity_name ;;
    description: ""
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}.stage_name ;;
    description: ""
  }

  dimension: benefit_referrals_contract_type {
    label: "Contract Type"
    type: string
    sql: ${TABLE}.benefit_referrals_contract_type ;;
    description: "These fields are used for analysis of benefit referrals, which are tracked in the Opportunity object on Salesforce despite
    not being actual opportunities (i.e. they don't have products, no sales cycle etc), just revenue we get from referring customers
    to other companies"
  }

  dimension: benefit_referrals_benefit_category_type {
    label: "Benefit Category Type"
    type: string
    sql: ${TABLE}.benefit_referrals_benefit_category_type ;;
    description: "These fields are used for analysis of benefit referrals, which are tracked in the Opportunity object on Salesforce despite
    not being actual opportunities (i.e. they don't have products, no sales cycle etc), just revenue we get from referring customers
    to other companies"
  }

  dimension: benefit_type {
    label: "Benefit Type"
    type: string
    sql: ${TABLE}.benefit_referrals_benefit_category_type ;;
    description: "Benefit type refers to the opportunity raised on Salesforce, whether procuring a benefit from a PEO benefit provider or referring to a partner."
  }

  dimension: benefit_referrals_referral_country {
    label: "Referral Country"
    type: string
    sql: ${TABLE}.benefit_referrals_referral_country ;;
    description: "These fields are used for analysis of benefit referrals, which are tracked in the Opportunity object on Salesforce despite
    not being actual opportunities (i.e. they don't have products, no sales cycle etc), just revenue we get from referring customers
    to other companies"
  }

  dimension: benefit_referrals_benefit_list {
    label: "Referral List"
    type: string
    sql: ${TABLE}.benefit_referrals_benefit_list ;;
    description: "These fields are used for analysis of benefit referrals, which are tracked in the Opportunity object on Salesforce despite
    not being actual opportunities (i.e. they don't have products, no sales cycle etc), just revenue we get from referring customers
    to other companies"
  }

  dimension: benefit_referrals_vendor_name {
    label: "Vendor Name"
    type: string
    sql: ${TABLE}.benefit_referrals_vendor_name ;;
    description: "These fields are used for analysis of benefit referrals, which are tracked in the Opportunity object on Salesforce despite
    not being actual opportunities (i.e. they don't have products, no sales cycle etc), just revenue we get from referring customers
    to other companies"
  }

  dimension: benefit_referrals_opportunity_progress {
    label: "Opportunity Progress"
    type: string
    sql: ${TABLE}.benefit_referrals_opportunity_progress ;;
    description: "These fields are used for analysis of benefit referrals, which are tracked in the Opportunity object on Salesforce despite
    not being actual opportunities (i.e. they don't have products, no sales cycle etc), just revenue we get from referring customers
    to other companies"
  }

  dimension: benefit_referrals_client_want_open_market_or_ichra {
    label: "Client Want Open Market or ICHRA"
    type: string
    sql: ${TABLE}.benefit_referrals_client_want_open_market_or_ichra ;;
    description: ""
  }

  dimension: benefit_referrals_client_want_to_transfer_existing_benefit {
    label: "Client Want to Transfer Existing Benefit"
    type: string
    sql: ${TABLE}.benefit_referrals_client_want_to_transfer_existing_benefit ;;
    description: ""
  }

  dimension: benefit_referrals_did_client_request_benefit_referral {
    label: "Did Client Request Benefit Referral"
    type: string
    sql: ${TABLE}.benefit_referrals_did_client_request_benefit_referral ;;
    description: ""
  }

  measure: amount {
    type: sum
    sql: ${TABLE}.amount ;;
    label: "$ Amount"
    description: ""
    value_format_name: usd_0
  }

  measure: num_opportunities {
    type: count
    label: "# Opportunities"
    description: ""
  }

  measure: num_opportunities_open {
    type: count
    filters: [stage_name: "-Closed%"]
    label: "# Opportunities Open"
    description: ""
  }

  measure: num_opportunities_closed_won {
    type: count
    filters: [stage_name: "Closed Won"]
    label: "# Opportunities Closed Won"
    description: ""
  }

  measure: num_opportunities_closed_lost {
    type: count
    filters: [stage_name: "Closed Lost"]
    label: "# Opportunities Closed Lost"
    description: ""
  }

  measure: win_rate {
    type: number
    sql: ${num_opportunities_closed_won} / nullif(${num_opportunities_closed_won} + ${num_opportunities_closed_lost}, 0) ;;
    label: "% Win Rate"
    description: "% of Closed opportuities that were Won (i.e. excluding open opps)"
    value_format_name: percent_1
  }

  dimension: benefit_referrals_eligible_ee_for_benefits_number {
    label: "Eligible EE for Benefits Number"
    type: string
    sql: ${TABLE}.benefit_referrals_eligible_ee_for_benefits_number ;;
    description: ""
  }

  dimension: benefit_referrals_eligible_employees {
    label: "Benefit Referrals Eligible Employees"
    type: string
    sql: ${TABLE}.benefit_referrals_eligible_employees ;;
    description: ""
  }

  dimension_group: opportunity_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opportunity_created_at ;;
    description: ""
  }

  dimension_group: opportunity_close {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opportunity_close_date ;;
    description: ""
  }

#}

}
