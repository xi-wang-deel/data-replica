view: prism_resource_requests {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_peo.prism_resource_requests
   -- if prod -- analytics.dbt_deel_peo.prism_resource_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:06/11/24;;
## Updated date:06/11/24;;
## Description:' Table to store PEO prism resource requests. Each row represents a request for a resource (Position, Work Location) by a client. ';;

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

  dimension: prism_resource_request_id {
    type: number
    sql: ${TABLE}.prism_resource_request_id ;;
    description: "Unique identifier of Prism Resource Request"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "Unique public identifier for the record"
  }

  dimension: external_entity_id {
    type: string
    sql: ${TABLE}.external_entity_id ;;
    description: "Deel’s Legal Entity public id that this prism field request belongs"
  }

  dimension: contract_id {
    type: string
    hidden: yes
    sql: ${TABLE}.contract_id ;;
    description: "Array containing contract ID's that applied for the resource"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Description from the resource"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The status for the request"
  }

  dimension: resource {
    type: string
    sql: ${TABLE}.resource ;;
    description: "Resource that request from prism"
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
    description: ""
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
    description: ""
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
