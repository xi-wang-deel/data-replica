view: dim_contract_work_location_addresses {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.dim_contract_work_location_addresses
   -- if prod -- analytics.deel_hr.dim_contract_work_location_addresses
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:05/15/25;;
## Updated date:05/15/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_work_location_address_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.contract_work_location_address_id ;;
    description: "PK of the table."
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "FK to contracts table. Which contract is this work location related to."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID, FK to organizations table."
  }

  dimension: remote_address_id {
    type: number
    sql: ${TABLE}.remote_address_id ;;
    description: "FK to addresses table. This address is valid when work_location_address_type is REMOTE."
  }

  dimension: entity_address_id {
    type: string
    sql: ${TABLE}.entity_address_id ;;
    description: "FK to entity_addresses table. This value is valid when type is OFFICE, legal entities addresses are saved on a different table than regular addresses."
  }

  dimension: work_location_address_type {
    type: string
    sql: ${TABLE}.work_location_address_type ;;
    description: "Work Location type (REMOTE, OFFICE)"
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Active boolean to determine/fetch active work locations per contract."
  }

  dimension: is_original_work_location_address {
    type: yesno
    sql: ${TABLE}.is_original_work_location_address ;;
    description: "Whether the work location address is the first ever created for this contract."
  }

  dimension: end_date {
    type: date
    sql: ${TABLE}.end_date ;;
    description: "end date of the work location, can be backdated"
  }

  dimension: effective_date {
    type: date
    sql: ${TABLE}.effective_date ;;
    description: "start date of the work location, can be backdated"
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
    description: "Last update date"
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
    description: "Creation date"
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count {
    hidden: no
    type: count
  }


#}


}
