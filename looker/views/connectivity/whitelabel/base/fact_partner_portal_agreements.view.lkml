view: fact_partner_portal_agreements {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_partner_portal_agreements
   -- if prod -- analytics.connectivity.fact_partner_portal_agreements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:06/25/25;;
## Updated date:06/25/25;;
## Description:'This models shows Partner Portal agreements for Deel's partner organizations.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: partner_portal_agreement_id {
    type: number
    sql: ${TABLE}.partner_portal_agreement_id ;;
    description: "ID of the partner portal agreement."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "ID of the partner organization."
  }

  dimension: created_by_profile_id {
    type: number
    sql: ${TABLE}.created_by_profile_id ;;
    description: "ID of the admin profile who created the partnership."
  }

  dimension: sfdc_partner_id {
    type: string
    sql: ${TABLE}.sfdc_partner_id ;;
    description: "Unique Salesforce identifier for the partner."
  }

  dimension: agreement_type {
    type: string
    sql: ${TABLE}.agreement_type ;;
    description: "Type of partner agreement."
  }

  dimension: partner_manager_email {
    type: string
    sql: ${TABLE}.partner_manager_email ;;
    description: "Email address of the partner manager."
  }

  dimension: revenue_share_percentage {
    type: number
    sql: ${TABLE}.revenue_share_percentage ;;
    description: "Percentage of revenue shared with partner."
  }

  dimension: revenue_share_months {
    type: number
    sql: ${TABLE}.revenue_share_months ;;
    description: "Months of revenue shared with partner."
  }

  dimension: is_partner_portal_enabled {
    type: yesno
    sql: ${TABLE}.is_partner_portal_enabled ;;
    description: "True if partner portal is enabled."
  }

  dimension: is_reseller_program_active {
    type: yesno
    sql: ${TABLE}.is_reseller_program_active ;;
    description: "Flag to indicate that the organization has reseller program activated."
  }

  dimension_group: agreement_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.agreement_start_date ;;
    description: "Start date of the partner agreement."
  }

  dimension_group: agreement_end {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.agreement_end_date ;;
    description: "End date of the partner agreement."
  }

  dimension_group: partner_portal_enabled_at {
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
    sql: ${TABLE}.partner_portal_enabled_at ;;
    description: "Timestamp when the partner organization enabled the portal."
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "The timestamp when the row was created."
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The timestamp when the row was updated."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations"
  }

  measure: count_partner_portal_agreements {
    type: count_distinct
    sql: ${partner_portal_agreement_id} ;;
    description: "Count distinct number of partner portal agreements"
  }

  measure: count_partner_portal_enabled {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_partner_portal_enabled: "yes"]
    description: "Count distinct number of partner organizations with portal enabled"
  }

  measure: count_reseller_program_active {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_reseller_program_active: "yes"]
    description: "Count distinct number of partner organizations with reseller program active"
  }



#}
}
