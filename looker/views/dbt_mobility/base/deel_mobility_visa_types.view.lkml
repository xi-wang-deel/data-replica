view: deel_mobility_visa_types {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.deel_mobility_visa_types
    -- if prod -- analytics.dbt_mobility.deel_mobility_visa_types
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:10/23/23;;
## Updated date:10/23/23;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [id,
             requirement_id,
             country,
             region,
             name]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    type: string
    sql: ${TABLE}.id ;;
    description: "id of the record"
  }

  dimension: requirement_id {
    type: string
    sql: ${TABLE}.requirement_id ;;
    description: "Id of the visa type requirement"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "country code of the record"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.deel_mobility_region ;;
    description: "deel mobility region of the country"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "name of the record"
  }

  dimension: fee_currency {
    type: string
    sql: ${TABLE}.fee_currency ;;
    description: "Visa requirements and fees: fee currency"
  }

  dimension: support_type {
    type: string
    sql: ${TABLE}.support_type ;;
    description: "Array with the types of support this visa type offers"
  }

  dimension: visa_requirements {
    type: string
    sql: ${TABLE}.visa_requirements ;;
    description: "Requirements for the visa to be given to someone, deprecated column after country manager was released"
  }

  dimension: salary_currency {
    type: string
    sql: ${TABLE}.salary_currency ;;
    description: "currency of the salary the visa will be in"
  }

  dimension: salary_minimum {
    type: string
    sql: ${TABLE}.salary_minimum ;;
    description: "Minimum salary permitted by the visa"
  }

  dimension: maximum_timeline {
    type: string
    sql: ${TABLE}.maximum_timeline ;;
    description: "Maximum salary permitted by the visa"
  }

  dimension: minimum_timeline {
    type: string
    sql: ${TABLE}.minimum_timeline ;;
    description: "minimum time it takes to process a visa"
  }

  dimension: is_sponsored_by_deel {
    type: yesno
    sql: ${TABLE}.is_sponsored_by_deel ;;
    description: "is the visa sponsored by deel"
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
    description: "timestamp of the record creation"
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
    description: "timestamp of the last record update"
  }

  dimension: salary_required {
    type: number
    sql: ${TABLE}.salary_required ;;
    description: "salary currency required for the visa"
  }

  dimension: currency_required {
    type: string
    sql: ${TABLE}.currency_required ;;
    description: "salary currency required for the visa"
  }

  dimension: education_level_required {
    type: string
    sql: ${TABLE}.education_level_required ;;
    description: "education level required for the visa"
  }

  dimension: experience_required {
    type: string
    sql: ${TABLE}.experience_required ;;
    description: "time of experience required for the visa"
  }

  dimension: age_required {
    type: number
    sql: ${TABLE}.age_required ;;
    description: "minimum age for the visa"
  }

  dimension: fee {
    type: number
    sql: ${TABLE}.fee ;;
    description: "Amount charged for the visa type"
  }

  dimension: employment_duration_required {
    type: string
    sql: ${TABLE}.employment_duration_required ;;
    description: "employment duration required for the visa"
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
