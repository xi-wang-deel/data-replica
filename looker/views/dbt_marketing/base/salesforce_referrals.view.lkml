view: salesforce_referrals {
  sql_table_name:
    -- if dev -- dev_analytics.salesforce.salesforce_referrals
    -- if prod -- analytics.salesforce.salesforce_referrals
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:11/19/23;;
## Updated date:11/19/23;;
## Description:The didn't get generated when running create_lookml_view :( ;;

#}

##################
#---DIMENSIONS---#
##################

  dimension: referral_id {
    type: string
    sql: ${TABLE}.referral_id ;;
    description: "ID of the referral"
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "ID of the opportunity"
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "ID of the account"
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}.owner_id ;;
    description: "ID of the user who owns the referral"
  }

  dimension: csm_id {
    type: string
    sql: ${TABLE}.csm_id ;;
    description: "ID of the CSM"
  }

  dimension: pql_signal_list {
    type: string
    sql: ${TABLE}.pql_signal_list ;;
    description: "List of PQL signals that generated the referral"
  }

  dimension: products_of_interest {
    type: string
    sql: ${TABLE}.products_of_interest ;;
    description: "Products the user has specified an interest in"
  }

  dimension: record_type_id {
    type: string
    sql: ${TABLE}.record_type_id ;;
    description: "ID of the record type"
  }

  dimension: referral_name {
    type: string
    sql: ${TABLE}.referral_name ;;
    description: "Referral name"
  }

  dimension: referral_type {
    type: string
    sql: ${TABLE}.referral_type ;;
    description: "Type of referral"
  }

  dimension: referral_stage {
    type: string
    sql: ${TABLE}.referral_stage ;;
    description: "Stage the referral is in"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the referral"
  }

  dimension: call_result {
    type: string
    sql: ${TABLE}.call_result ;;
    description: "Result of the call"
  }

  dimension: reason {
    type: string
    sql: ${TABLE}.reason ;;
    description: "Reason of the result"
  }

  dimension_group: referral_created_at {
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
    sql: ${TABLE}.referral_created_at ;;
    description: "Time when the referral was created"
  }


}
