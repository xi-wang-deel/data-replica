view: rpt_sales_crediting_bookings {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_commissions.rpt_sales_crediting_bookings
   -- if prod -- analytics.rpt_commissions.rpt_sales_crediting_bookings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:08/06/24;;
## Updated date:08/06/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [id,
      credited_owner_name,
      account_id,
      organization_id,
      company_name,
      opportunity_id,
      quote_number,
      quote_status,
      product_name_sfdc,
      credited_date,
      prepaid_contract_ids,
      total_commitment_usd,
      prior_commitment_usd,
      incremental_commitment_usd,
      year_1,
      year_2,
      year_3,
      year_4,
      year_5]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    hidden: yes
    type: number
    sql: ${TABLE}.id ;;
    description: "Ordered ID used for sorting and filtering in Deel Admin"
  }

  dimension: uid {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.uid ;;
    description: "Unique ID built in DBT"
  }

  dimension: is_credited {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_credited ;;
    description: "If the credit status is true and is in the primary territory, then true."
  }

  dimension: is_product_credit_eligible {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_product_credit_eligible ;;
    description: "True if the product code is not 'GP End of the Year Report','Loyalty Credit','MOB-SA','PEO Implementation Fee','Franchise Registration Setup & Service Fee' or 'Payroll Registration Setup & Service Fee'"
  }

  dimension: is_signed {
    group_label: "Booleans"
    type: yesno
    sql:  coalesce(${TABLE}.is_signed,false) = true  ;;
    description: "Checks if the contract linked to this credit is signed"
  }

  dimension: is_synced {
    group_label: "Booleans"
    type: yesno
    sql:  coalesce(${TABLE}.is_synced,false) = true  ;;
    description: "True if the contract comes from an order form."
  }

  dimension: is_payment_initiated {
    group_label: "Booleans"
    type: yesno
    sql: coalesce(${TABLE}.is_payment_initiated,false) = true ;;
    description: "True if the contract in the order form has a payment date."
  }

  dimension: has_valid_contract {
    group_label: "Booleans"
    type: yesno
    sql:  coalesce(${TABLE}.has_valid_contract,false) = true  ;;
    description: "True if the contract in the order form is considered valid (not cancelled or terminated)."
  }

  dimension: crediting_month {
    hidden: yes #already in the credited date
    type: string
    sql: ${TABLE}.crediting_month ;;
    description: "Month of the crediting event"
  }

  dimension: account_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "SFDC Account ID for the credited organization"
    link: {
      label: "See it in Salesforce"
      url: "https://deel.lightning.force.com/{{ value }}"
    }
  }

  dimension: organization_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID of the credited organization"
    link: {
      label: "See it in Admin"
      url: "https://admin.deel.network/organizations/{{ value }}/overview"
    }
  }

  dimension: company_name {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Name of the credited organization"
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "Opportunity ID associated with the Order Form"
    link: {
      label: "See it in Salesforce"
      url: "https://deel.lightning.force.com/{{ value }}"
    }
  }

  dimension: quote_number {
    group_label: "Quote"
    type: string
    sql: ${TABLE}.quote_number ;;
    description: "Quote number of the order form"
  }

  dimension: quote_status {
    group_label: "Quote"
    type: string
    sql: ${TABLE}.quote_status ;;
    description: "Quote status of the order form"
  }

  dimension: prepaid_contract_ids {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.prepaid_contract_ids ;;
    description: "Lists the prepaid contract IDs linked to the order form."
  }

  dimension: crediting_owner_type {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.crediting_owner_type ;;
    description: "Defines the Owner type of the credit. Can be Core or Specialist."
  }

  dimension: credited_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.credited_owner_id ;;
    description: "SFDC Id of the credit owner"
  }

  dimension: quote_payment_frequency {
    group_label: "Quote"
    type: string
    sql: ${TABLE}.quote_payment_frequency ;;
    description: "Payment Frenquency of the quote linked to the credit."
  }

  dimension: quote_agreement_term {
    group_label: "Quote"
    type: string
    sql: ${TABLE}.quote_agreement_term ;;
    description: "Agreement Terms of the quote linked to the credit."
  }

  dimension: product_name_sfdc {
    group_label: "Product"
    type: string
    sql: ${TABLE}.product_name_sfdc ;;
    description: "Name of the Product linked to the credit. Matches the SFDC product names."
  }

  dimension: product_category_comp {
    group_label: "Product"
    type: string
    sql: ${TABLE}.product_category_comp ;;
    description: "Product Category for Compensation."
  }

  dimension: product_credit_type {
    group_label: "Product"
    type: string
    sql: ${TABLE}.product_credit_type ;;
    description: "Defines the credit type per product. can be cross-sell or expansion."
  }

  dimension: is_product_sor {
    group_label: "Product"
    type: yesno
    sql: ${TABLE}.is_product_sor ;;
    description: "True if the product code matches one of the following: 'ENG', 'GP', 'PEO-T1', 'PEO-T2', 'USP'. SoR stands for system-of-record."
  }

  dimension_group: closed_won {
    group_label: "Closed Won Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.closed_won_date ;;
    description: "Closed Won date of the opportunity in Salesforce."
  }


  dimension_group: signed {
    group_label: "Signed Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.signed_date ;;
    description: "Order form signed date"
  }

  dimension_group: first_contract_created {
    group_label: "First Contract Created Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.first_contract_created_date ;;
    description: "Date of the first contract linked to the order form"
  }

  dimension_group: first_payment {
    group_label: "First Payment Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.first_payment_date ;;
    description: "Date of the first payment linked to the order form"
  }

  dimension_group: credited {
    group_label: "Credited Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.credit_at ;;
    description: "The related crediting event date. For `CORE` owners it is the `first_payment_at` and for `SPECIALIST` owners it is the `contract_created_at` date."
  }

  dimension: year_1 {
    type: string
    sql: ${TABLE}.year_1 ;;
    description: "Amount planned for Year 1 in Order Form"
  }

  dimension: year_2 {
    type: string
    sql: ${TABLE}.year_2 ;;
    description: "Amount planned for Year 2 in Order Form"
  }

  dimension: year_3 {
    type: number
    sql: ${TABLE}.year_3 ;;
    description: "Amount planned for Year 3 in Order Form"
  }

  dimension: year_4 {
    type: number
    sql: ${TABLE}.year_4 ;;
    description: "Amount planned for Year 4 in Order Form"
  }

  dimension: year_5 {
    type: number
    sql: ${TABLE}.year_5 ;;
    description: "Amount planned for Year 5 in Order Form"
  }

  dimension: total_commitment_usd {
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.total_commitment_usd ;;
    description: "Total Committed amount in Order Form"
  }

  dimension: prior_commitment_usd {
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.prior_commitment_usd ;;
    description: "For superseding Order Forms, the prior Committed amount in Order Form"
  }

  dimension: segment {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.segment ;;
    description: "Segment of the assigned crediting owner in SFDC"
  }

  dimension: region {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of the assigned crediting owner in SFDC"
  }

  dimension: sub_region {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub-Region of the assigned crediting owner in SFDC"
  }

  dimension: credited_owner_team {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_team ;;
    description: "Credited owner team based on Salesforce."
  }

  dimension: credited_owner_name {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_name ;;
    description: "Name of the assigned crediting owner in SFDC"
  }

  dimension: credited_owner_email {
    hidden: yes
    type: string
    sql: ${TABLE}.credited_owner_email ;;
    description: "Email of the assigned crediting owner in SFDC"
  }

  dimension: credited_owner_manager {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_manager ;;
    description: "Credited owner Manager based on Salesforce."
  }

  dimension: credited_owner_manager_email_deelhr {
    hidden: yes
    type: string
    sql: ${TABLE}.credited_owner_manager_email_deelhr ;;
    description: "Manager email of the assigned crediting owner in DeelHR"
  }

  dimension: credited_owner_job_title {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_job_title ;;
    description: "Job title of the assigned crediting owner in DeelHR"
  }

  dimension: snapshot_date {
    hidden: yes
    type: date
    sql: ${TABLE}.snapshot_date ;;
    description: "Date of the Snapshot"
  }

  dimension: is_live {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_live ;;
    description: ""
  }

  dimension: is_audit_override {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_audit_override ;;
    description: "Defines if the row is coming from the Audit File."
  }

  dimension: audit_file_row {
    hidden: yes
    type: number
    sql: ${TABLE}.audit_file_row ;;
    description: "Describes the row in the audit file that relates to the credit row."
  }

  dimension: is_superseding {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_superseding ;;
    description: "Flags if the order form is superseding the original one for the Account"
  }

  dimension: is_closed_won {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_closed_won ;;
    description: "True if the opportunity linked to the Order Form is closed won"
  }

  dimension: opportunity_stage {
    type: string
    sql: ${TABLE}.opportunity_stage ;;
    description: "Stage of the opportunity linked to the Order Form"
  }

  dimension: product_code {
    hidden: yes
    type: string
    sql: ${TABLE}.product_code ;;
    description: "Product Code from Salesforce linked to the Order Form of the credit."
  }

  dimension: primary_product_code {
    group_label: "Product"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary Product Code of the product code."
  }

  dimension: incremental_commitment_usd {
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.incremental_commitment_usd ;;
    description: "Only for Superseending Order Forms. It represents the incremental amount compared with the previous Order Form."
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
