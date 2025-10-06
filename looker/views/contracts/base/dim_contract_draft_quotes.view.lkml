
view: dim_contract_draft_quotes {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.dim_contract_draft_quotes
   -- if prod -- analytics.contracts.dim_contract_draft_quotes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:04/25/25;;
## Updated date:04/25/25;;
## Description:'This model contains all information regarding quotes that are currently in a draft state';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: draft_quote_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.draft_quote_id ;;
    description: "Unique identifier of Draft Quote"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Reference to the Contract created by draft quote"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization belongs draft quote"
  }

  dimension: created_by_profile_id {
    type: number
    sql: ${TABLE}.created_by_profile_id ;;
    description: "Profile that created the draft quote"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Contract type of draft quote"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Date when the draft quote was created"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date when the draft quote was last updated"
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_draft_quotes {
    type: count_distinct
    sql: ${draft_quote_id} ;;
    description: "Count all distinct draft quotes"
  }

#}

}
