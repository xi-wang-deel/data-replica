view: peo_benefit_groups {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_peo.peo_benefit_groups
   -- if prod -- analytics.dbt_deel_peo.peo_benefit_groups
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:05/14/24;;
## Updated date:05/14/24;;
## Description:' Table that maps PEO clients to Benefit Groups retrieved from Prism. A single client can have multiple Benefit Groups. ';;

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

  dimension: peo_benefit_group_id {
    type: number
    sql: ${TABLE}.peo_benefit_group_id ;;
    description: "Unique identifier of PEO Benefit Group"
  }

  dimension: peo_client_id {
    type: number
    sql: ${TABLE}.peo_client_id ;;
    description: "Client id to which this benefit group belongs"
  }

  dimension: prism_group_id {
    type: string
    sql: ${TABLE}.prism_group_id ;;
    description: "The group Id on PrismHR"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "The group name on PrismHR"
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
    description: "When benefit group was created"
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
    description: "When benefit group was last updated"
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
