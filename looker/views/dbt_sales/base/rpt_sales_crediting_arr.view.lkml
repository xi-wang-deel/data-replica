view: rpt_sales_crediting_arr {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_commissions.rpt_sales_crediting_arr
   -- if prod -- analytics.dbt_commissions.rpt_sales_crediting_arr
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
    fields: [id, account_id, organization_id, company_name, revenue_stream.new_revenue_stream, credited_date, credit_status, credited_mrr,credited_arr, credited_owner_name]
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
    description: "Unique ID created in DBT"
  }

  dimension: crediting_month {
    hidden: yes #already in credited date
    type: string
    sql: ${TABLE}.crediting_month ;;
    description: "Month of the crediting event"
  }

  dimension: account_id {
    hidden: yes
    type: string
    sql: ${TABLE}.account_id ;;
    description: "SFDC Account ID for the credited organization"
    link: {
      label: "See it in Salesforce"
      url: "https://deel.lightning.force.com/{{ value }}"
    }
  }

  dimension: company_name {
    hidden: yes #already in dim_organization
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Name of the credited organization"
  }

  dimension: credited_owner_id {
    hidden: yes
    type: string
    sql: ${TABLE}.credited_owner_id ;;
    description: "SFDC User ID of the credited owner. Assigned Account owner at the date of the crediting event."
  }

  dimension: organization_id {
    hidden: yes
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID of the credited organization"
    link: {
      label: "See it in Admin"
      url: "https://admin.deel.network/organizations/{{ value }}/overview"
    }

  }

  dimension: contract_id {
    hidden: yes
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID of the credit line, when contract-related. Null if organization level."
  }

  dimension: contract_category {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.contract_category ;;
    description: "Category of the related contract or `organization` if not related to contract"
  }

  dimension: crediting_value_rule {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.crediting_value_rule ;;
    description: "Defines what rule specified by RevOps is being used for the credit calculation."
  }

  dimension: revenue_stream_id {
    hidden: yes
    type: number
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Revenue stream ID assotiated with the crediting line"
  }

  dimension: crediting_window_start {
    group_label: "Crediting Details"
    type: date
    sql: ${TABLE}.crediting_window_start ;;
    description: "Start of the new business crediting window. Defined by the date where the organization's first payment or deposit happened."
  }

  dimension: crediting_window_end {
    group_label: "Crediting Details"
    type: date
    sql: ${TABLE}.crediting_window_end ;;
    description: "End of the new business crediting window. Defined by RevOps Rules of Engagement based on owner team and segment."
  }

  dimension_group: credited {
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.credit_at ;;
    description: "The related crediting event timestamp"
  }

  dimension: credited_mrr {
    hidden: yes
    type: string
    sql: ${TABLE}.credited_mrr ;;
    description: "The total credited MRR"
  }

  dimension: credited_arr {
    hidden: yes
    type: string
    sql: ${TABLE}.credited_arr ;;
    description: "The total credited ARR (MRR * 12)"
  }

  dimension: segment {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.segment ;;
    description: "Segment of the assigned crediting owner in SFDC"
  }

  dimension: region {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of the assigned crediting owner in SFDC"
  }

  dimension: sub_region {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub-Region of the assigned crediting owner in SFDC"
  }

  dimension: credited_owner_team {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_team ;;
    description: "Team of the assigned crediting owner in SFDC"
  }

  dimension: credited_owner_name {
    group_label: "> Sales Rep"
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
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_manager ;;
    description: "Name of the assigned crediting owner Manager in SFDC"
  }

  dimension: credited_owner_current_manager_email_deelhr {
    hidden: yes
    type: string
    sql: ${TABLE}.credited_owner_current_manager_email_deelhr ;;
    description: "Email of the assigned crediting owner Manager in SFDC"
  }

  dimension: credited_owner_job_title {
    group_label: "> Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_job_title ;;
    description: "Job title of the assigned crediting owner in DeelHR"
  }

  dimension: crediting_role {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.crediting_role ;;
    description: "The crediting role ('New business', 'Expansion', 'Both') taken from the salesforce role
 e.g. Global Workforce Consultant is mapped to 'Expansion'"
  }

  dimension: credit_status {
    group_label: "Crediting Details"
    type: string
    sql: ${TABLE}.credit_status ;;
    description: "Defines if it's new business or expansion"
  }

  dimension: is_primary_territory {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_primary_territory ;;
    description: "Calculated in the code for all additions data. It takes the salesforce field ae_territory_designation to return a boolean of if this account is primary territory or not. It's needed as reps can 'babysit' other territories but they wont be compensated for these"
  }

  dimension: snapshot_date {
    hidden: yes
    type: date
    sql: ${TABLE}.snapshot_date ;;
    description: "Date of the snapshot."
  }

  dimension: is_live {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_live ;;
    description: "Defines if the credit is already live or not."
  }

  dimension: is_window_exception {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_window_exception ;;
    description: "True if the crediting event falls inside a crediting window extension exception"
  }

  dimension: requested_exception_days {
    group_label: "Crediting Details"
    type: number
    sql: ${TABLE}.requested_exception_days ;;
    description: "Number of days requested for the crediting window extension exception"
  }

  dimension: is_audit_override {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_audit_override ;;
    description: "Defines if the row is coming from the Audit File."
  }

  dimension: audit_file_row {
    group_label: "Crediting Details"
    hidden: yes
    type: number
    sql: ${TABLE}.audit_file_row ;;
    description: "Describes the row in the audit file that relates to the credit row."
  }

  dimension: is_credit_status_due {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_credit_status_due ;;
    description: "Compares credit role and credit status. If they don't match, then its false."
  }

  dimension: is_credited {
    group_label: "Booleans"
    hidden: yes #already filtered in the refined view
    type: yesno
    sql: ${TABLE}.is_credited ;;
    description: "Defines if the credit was already paid."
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
