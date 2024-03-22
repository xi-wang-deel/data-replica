view: organization_eor_deposit_rules {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_eor_experience.organization_eor_deposit_rules
    -- if prod -- analytics.dbt_deel_eor_experience.organization_eor_deposit_rules
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:01/08/24;;
## Updated date:01/08/24;;
## Description:'This model consolidates data on country-wide + organization-wide deposit exceptions per organization, and shows how many EOR contracts each exception applies to.';;

##################
#---DIMENSIONS---#
##################

#{

  dimension: eor_deposit_unique_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.eor_deposit_unique_id ;;
    description: "Unique key calculated as a concatenation of Organization ID and Country."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID."
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country where the Deposit exception applies."
  }

  dimension: exception_type {
    type: string
    sql: ${TABLE}.exception_type ;;
    description: "Type of exception. It could be 'Organization level' or 'Country level' exception."
  }

  dimension: exception_months {
    type: number
    sql: ${TABLE}.exception_months ;;
    description: "Number of deposit months of the exception. This is an exception from the default number of months, deposit_months, found in EOR Contracts data."
  }

  dimension_group: exception_added_at {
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
    sql: ${TABLE}.exception_added_at ;;
    description: "Date when the exception was added"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: num_contracts {
    type: sum
    sql: ${TABLE}.num_contracts ;;
    description: "Number of EOR contracts for which the deposit exception applies."
  }

#}

}
