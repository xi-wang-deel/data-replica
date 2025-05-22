view: fact_peo_garnishments {
  sql_table_name:
   -- if dev -- dev_analytics.peo.fact_peo_garnishments
   -- if prod -- analytics.peo.fact_peo_garnishments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:05/21/25;;
## Updated date:05/21/25;;
## Description:'Garnishments data from PEO Contracts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: peo_garnishment_id {
    type: number
    sql: ${TABLE}.peo_garnishment_id ;;
    description: "Unique identifier of garnishment"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "Public ID of garnishment"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables."
  }

  dimension: peo_contract_id {
    type: number
    sql: ${TABLE}.peo_contract_id ;;
    description: "PEO (Prism) Contract ID of the employee"
  }

  dimension: peo_file_id {
    type: string
    sql: ${TABLE}.peo_file_id ;;
    description: "Foreign key PEO file to which this row will be related"
  }

  dimension: deel_requested_profile_id {
    type: number
    sql: ${TABLE}.deel_requested_profile_id ;;
    description: "Deel profile ID of requester"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Garnishment name"
  }

  dimension: reject_reason {
    type: string
    sql: ${TABLE}.reject_reason ;;
    description: "Reason for the Update"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of Garnishment"
  }

  dimension_group: rejected_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.rejected_at ;;
    description: "Date of the reject was made"
  }

  dimension_group: requested_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.requested_at ;;
    description: "Date of the request was made"
  }

  dimension_group: activated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Date of the request to prism has active"
  }

  dimension_group: settled_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.settled_at ;;
    description: "Date of the request to prism has settled"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Date of record creation"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date of the record last update"
  }

#}

}
