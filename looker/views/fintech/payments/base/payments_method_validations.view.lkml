view: payments_method_validations {
    sql_table_name:
        -- if dev -- dev_analytics.payments.dim_payments_method_validations
        -- if prod -- analytics.payments.dim_payments_method_validations
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIA_VILA' ;;
## Created date:02/01/24;;
## Updated date:02/01/24;;
## Description:'Table for storing the payment method validation outcomes.';;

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

  dimension: payment_method_validation_id {
    hidden:  yes
    type: number
    sql: ${TABLE}.payment_method_validation_id ;;
    description: "Primary key"
  }

  dimension: payment_method_uuid {
    type: string
    sql: ${TABLE}.payment_method_uuid ;;
    description: "References `payments.method.uuid`"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "validation type performed on method: verification, provider, manual"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "validation status: failed, successful"
  }

  dimension: verification_category {
    type: string
    sql: ${TABLE}.verification_category ;;
    description: "Category for verification type of method validation"
  }

  dimension: verification_status {
    type: string
    sql: ${TABLE}.verification_status ;;
    description: "Status for verification type of method validation"
  }

  dimension: verification_score {
    type: number
    sql: ${TABLE}.verification_score ;;
    description: "The score relating to how well the beneficiary name and the contractor name match. 0 is not at all and 100 is perfect match."
  }

  dimension_group: validated_at {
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
    sql: ${TABLE}.validated_at ;;
    description: "timestamp when validation was performed, provided by server"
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
