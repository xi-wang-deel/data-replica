view: dim_payment_beneficiaries {
  sql_table_name:
   -- if dev -- dev_analytics.payments.dim_payment_beneficiaries
   -- if prod -- analytics.payments.dim_payment_beneficiaries
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'VISHAL_GANDHI' ;;
## Created date:06/16/25;;
## Updated date:06/16/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: beneficiary_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.beneficiary_id ;;
    description: "sequential internal id"
  }

  dimension: client_ref {
    type: string
    sql: ${TABLE}.client_ref ;;
    description: "external id of beneficiary, references different external sources depending on payout type of payment request"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "profile id of beneficiary"
  }

  dimension: hris_profile_id {
    type: string
    sql: ${TABLE}.hris_profile_id ;;
    description: "hris profile id of beneficiary"
  }

  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}.beneficiary_name ;;
    description: "name of beneficiary"
  }

  dimension_group: created {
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
    description: "created at timestamp of record"
  }

  dimension_group: updated {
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
    description: "updated at timestamp of record"
  }

#}

}
