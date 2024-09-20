view: deel_mobility_visa_types {
    sql_table_name:
    -- if dev -- dev_analytics.mobility.deel_mobility_visa_types
    -- if prod -- analytics.mobility.deel_mobility_visa_types
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:09/18/24;;
## Updated date:09/18/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    type: string
    sql: ${TABLE}.id ;;
    description: "Unique Id for the record"
  }

  dimension: requirement_id {
    type: string
    sql: ${TABLE}.requirement_id ;;
    description: "Visa requirement id"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "visa type country"
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}.deel_region ;;
    description: "deel region of the visa type country"
  }

  dimension: country_has_eor_support {
    type: yesno
    sql: ${TABLE}.country_has_eor_support ;;
    description: "does Deel provide eor support in the country"
  }

  dimension: country_has_standalone_support {
    type: yesno
    sql: ${TABLE}.country_has_standalone_support ;;
    description: "does Deel provide standalone support in the country"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "visa type name"
  }

  dimension: fee_currency {
    type: string
    sql: ${TABLE}.fee_currency ;;
    description: "visa type fee currency"
  }

  dimension: fee {
    type: number
    sql: ${TABLE}.fee ;;
    description: "visa type fee"
  }

  dimension: support_type {
    type: string
    sql: ${TABLE}.support_type ;;
    description: "visa type support type"
  }

  dimension: visa_requirements {
    type: string
    sql: ${TABLE}.visa_requirements ;;
    description: "visa type salary requirements"
  }

  dimension: salary_currency {
    type: string
    sql: ${TABLE}.salary_currency ;;
    description: "visa type salary currency"
  }

  dimension: salary_minimum {
    type: string
    sql: ${TABLE}.salary_minimum ;;
    description: "visa type minimum salary"
  }

  dimension: maximum_timeline {
    type: string
    sql: ${TABLE}.maximum_timeline ;;
    description: "visa type maximum timeline to obtain"
  }

  dimension: minimum_timeline {
    type: string
    sql: ${TABLE}.minimum_timeline ;;
    description: "visa type minimum timeline to obtain"
  }

  dimension: is_sponsored_by_deel {
    type: yesno
    sql: ${TABLE}.is_sponsored_by_deel ;;
    description: "is the visa sponsored by us"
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
    description: "timestamp for record creation"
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
    description: "timestamp for record last update"
  }

  dimension: salary_required {
    type: number
    sql: ${TABLE}.salary_required ;;
    description: "Minimum salary required for the visa"
  }

  dimension: currency_required {
    type: string
    sql: ${TABLE}.currency_required ;;
    description: "Currency the salary will be paid in"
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
    description: "minimum age required for the visa"
  }

  dimension: employment_duration_required {
    type: string
    sql: ${TABLE}.employment_duration_required ;;
    description: "employment duration required for the visa"
  }

#}

}
