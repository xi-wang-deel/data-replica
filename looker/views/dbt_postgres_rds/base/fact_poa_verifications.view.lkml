view: fact_poa_verifications {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_poa_verifications
    -- if prod -- analytics.dbt_postgres_rds.fact_poa_verifications
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

#{

## Owner: Bohdan Karasov
## Created date: 11/14/23
## Updated date: 11/14/23
## Description: This model saves the results of proof of address verification process

#}

  ##################
  #---PARAMETERS---#
  ##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }
#}

  ##################
  #---DIMENSIONS---#
  ##################

#{

  dimension: poa_verification_id {
    type: number
    sql: ${TABLE}.poa_verification_id ;;
    primary_key: yes
    description: "Id of verification"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "Link to profile table"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Verification status"
  }

  dimension: rejection_reasons {
    type: string
    sql: ${TABLE}.rejection_reasons ;;
    description: "The list of rejection reasons"
  }

  dimension: rejection_comment {
    type: string
    sql: ${TABLE}.rejection_comment ;;
    description: "Other rejection reasons"
  }

  dimension: verifier_error {
    type: string
    sql: ${TABLE}.verifier_error ;;
    description: "Error text returned by verifier"
  }

  dimension: billing_country {
    type: string
    sql: ${TABLE}.billing_country ;;
    description: "Billing country code"
  }

  dimension: billing_state {
    type: string
    sql: ${TABLE}.billing_state ;;
    description: "Billing state"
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
    description: "Time when verification record was created"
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
    description: "Time when verification record was updated"
  }

  dimension_group: completed {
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
    sql: ${TABLE}.completed_at ;;
    description: "Time when verification record was completed (status = approved, rejected)"
  }

  dimension: personal_info {
    type: string
    sql: ${TABLE}.personal_info ;;
    description: "Json with personal data"
  }

  dimension: billing_address {
    type: string
    sql: ${TABLE}.billing_address ;;
    description: "Json with billing data"
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}.created_date_category ;;
    description: "Column for back-office cleanliness dashboard"
  }

#}

  ##################
  #------SETS------#
  ##################

#{

    set: detail {
      fields: [
        card_user.admin_user_link,
        poa_verification_id,
        created_date,
        profile_id,
        status
      ]
    }

#}

  ##################
  #----MEASURES----#
  ##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

#}

}
