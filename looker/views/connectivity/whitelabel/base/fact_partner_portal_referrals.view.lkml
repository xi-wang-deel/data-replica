view: fact_partner_portal_referrals {
  sql_table_name: 
   -- if dev -- dev_analytics.connectivity.fact_partner_portal_referrals
   -- if prod -- analytics.connectivity.fact_partner_portal_referrals
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARCO_MONG' ;;
## Created date:08/05/25;;
## Updated date:08/05/25;;
## Description:'This view contains partner portal referral facts, including organization IDs, referral statuses, and timestamps.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: referral_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.referral_id ;;
    description: "Unique identifier for the partner portal referral."
  }

  dimension: partner_organization_id {
    type: number
    sql: ${TABLE}.partner_organization_id ;;
    description: "ID of the partner organization that made the referral."
  }

  dimension: referral_organization_id {
    type: number
    sql: ${TABLE}.referral_organization_id ;;
    description: "ID of the organization that was referred. Filled when linked to Salesforce, null for manually created referrals."
  }

  dimension: salesforce_account_id {
    type: string
    sql: ${TABLE}.salesforce_account_id ;;
    description: "Salesforce account ID associated with the referral."
  }

  dimension: referral_status {
    type: string
    sql: ${TABLE}.referral_status ;;
    description: "Current status of the referral (accepted, registered, submitted, rejected)."
  }

  dimension: referral_company_name {
    type: string
    sql: ${TABLE}.referral_company_name ;;
    description: "Name of the company that was referred."
  }

  dimension: referral_hq_country {
    type: string
    sql: ${TABLE}.referral_hq_country ;;
    description: "Country where the referred company's headquarters is located."
  }

  dimension: referral_contact_email {
    type: string
    sql: ${TABLE}.referral_contact_email ;;
    description: "Email address of the contact person at the referred company."
  }

  dimension: revenue_share {
    type: string
    sql: ${TABLE}.revenue_share ;;
    description: "Revenue share amount associated with the referral."
  }

  dimension_group: referral_accepted_at {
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
    sql: ${TABLE}.referral_accepted_at ;;
    description: "Timestamp when the referral was accepted."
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

##################
#---MEASUERS---#
##################
    
#{
  measure: referral_count {
    type: count_distinct
    sql: ${referral_id} ;;
    description: "Count of partner portal referrals."
  }
  
  measure: accepted_referral_count {
    type: count_distinct
    filters: [referral_status: "accepted"]
    sql: ${referral_id} ;;
    description: "Count of accepted partner portal referrals."
  }
  
  measure: rejected_referral_count {
    type: count_distinct
    filters: [referral_status: "rejected"]
    sql: ${referral_id} ;;
    description: "Count of rejected partner portal referrals."
  }

  measure: registered_referral_count {
    type: count_distinct
    filters: [referral_status: "registered"]
    sql: ${referral_id} ;;
    description: "Count of registered partner portal referrals."
  }

  measure: partner_organization_count {
    type: count_distinct
    sql: ${partner_organization_id} ;;
    description: "Count of distinct partner organizations that made referrals."
  }

  measure: referral_organization_count {
    type: count_distinct
    sql: ${referral_organization_id} ;;
    description: "Count of distinct organizations that were referred."
  }
#}

}
